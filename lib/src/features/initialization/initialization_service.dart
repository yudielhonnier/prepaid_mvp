// ignore_for_file: public_member_api_docs, sort_constructors_first, dead_code
import 'dart:developer';

import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:flutter/foundation.dart';
import 'package:prepaid/src/common/configuration/configuration.dart';
import 'package:prepaid/src/common/dependencies.dart';
import 'package:prepaid/src/common/local/dependencies.dart';
import 'package:prepaid/src/common/models/app_configuration.dart';
import 'package:prepaid/src/common/models/grouper.dart';
import 'package:prepaid/src/common/models/product.dart';
import 'package:prepaid/src/common/models/product_index.dart';
import 'package:prepaid/src/features/administration/application/merchant_service.dart';
import 'package:prepaid/src/features/auth/domain/auth_models.dart';
import 'package:prepaid/src/features/auth/presentation/controllers/auth_controller.dart';
import 'package:prepaid/src/features/images/dependencies.dart';
import 'package:prepaid/src/features/images/utils.dart';
import 'package:prepaid/src/features/products/common/application/carrier_services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'initialization_service.g.dart';

@Riverpod(keepAlive: true)
class InitializationService extends _$InitializationService {
  @override
  Stream<InitializationState> build() async* {
    try {
      final configuration = ref.watch(getConfigurationProvider);
      final showExecutionOnlyMode =
          ref.watch(showExecutionOnlyModeProvider).value ??
              configuration.executionOnlyMode.defaultValue;

      final appConfigurationRepo =
          await ref.watch(appConfigurationLocalRepositoryProvider.future);
      final conf = await appConfigurationRepo.get();

      // AUTH
      yield const InitializationState(
        process: InitializationProcessEnum.auth,
      );

      final auth = await ref.watch(authControllerProvider.future);

      if (auth.isUnauthenticated && !auth.isDemo) {
        yield const InitializationState(
          process: InitializationProcessEnum.error,
          processProgress: 0.0,
        );
        return;
      }

      final authRepository =
          await ref.watch(merchantLocalRepositoryProvider.future);

      final merchant = await authRepository.get();

      // Check if the merchant is different from the last update
      final isDifferentMerchant = merchant?.merchantId == null ||
          auth.merchantId != merchant!.merchantId;

      // Get the merchant ID to compare with the last update merchantId, it may change on development, not in production
      // Decide to initialize or not
      log('CONFI${conf?.lastUpdate!.difference(DateTime.now()).inDays}');
      if (!isDifferentMerchant &&
              conf != null &&
              conf.lastUpdate != null &&
              conf.lastUpdate!.difference(DateTime.now()).inDays ==
                  0 // same day
          ) {
        yield const InitializationState(
          process: InitializationProcessEnum.completed,
        );
        return;
      }

      //CHECK IF IS ALLOW EXECUTION MODE ONLY
      if (showExecutionOnlyMode) {
        yield const InitializationState(
          process: InitializationProcessEnum.completed,
        );
        return;
      }

      // PRODUCTS

      yield const InitializationState(
        process: InitializationProcessEnum.product,
      );

      await for (final progress in _updateProducts(auth)) {
        if (progress == -1) {
          //if an error occurs
          yield const InitializationState(
            process: InitializationProcessEnum.error,
            processProgress: 0.0,
          );
        }
        yield InitializationState(
          process: InitializationProcessEnum.product,
          processProgress: progress,
        );
      }

      // GROUPERS

      yield const InitializationState(
        process: InitializationProcessEnum.productGroups,
      );

      await _updateProductGroups(auth);

      // PRODUCT INDEX
      yield const InitializationState(
        process: InitializationProcessEnum.productIndex,
      );

      await _updateProductIndex(auth);

      // MERCHANT
      yield const InitializationState(
        process: InitializationProcessEnum.merchant,
      );

      await _updateMerchant(auth);

      // IMAGES
      yield const InitializationState(
        process: InitializationProcessEnum.images,
      );
      await for (final progress in _updateImages(auth.merchantId)) {
        yield InitializationState(
          process: InitializationProcessEnum.images,
          processProgress: progress,
        );
      }

      // Mark this as the last time the app is being initialized

      await appConfigurationRepo.save(
        AppConfiguration(
          lastUpdate: DateTime.now(),
        ),
      );

      yield const InitializationState(
        process: InitializationProcessEnum.completed,
      );
    } catch (e) {
      log(e.toString());

      yield const InitializationState(
        process: InitializationProcessEnum.error,
        processProgress: 0.0,
      );
    }
  }

  Future<void> forceUpdate() async {
    await deleteLocalData();

    ref.invalidateSelf();
    ref.invalidate(authControllerProvider);
  }

  Future<void> deleteLocalData() async {
    final confRepo =
        await ref.read(appConfigurationLocalRepositoryProvider.future);
    await confRepo.delete();

    final merchantRepo = await ref.read(merchantLocalRepositoryProvider.future);
    await merchantRepo.delete();

    final productRepo = await ref.read(productLocalRepositoryProvider.future);
    await productRepo.deleteMany();

    final productGroupRepo =
        await ref.read(productGroupLocalRepositoryProvider.future);
    await productGroupRepo.deleteMany();

    final productIndexRepo =
        await ref.read(productIndexLocalRepositoryProvider.future);
    await productIndexRepo.deleteMany();
  }

  Future<void> _updateMerchant(AuthData auth) async {
    final configuration = ref.watch(getConfigurationProvider);

    await configuration.services.merchant.save();
  }

  Stream<double> _updateProducts(AuthData auth) async* {
    final bsApi = ref.read<BsApi>(apiProvider);

    const productTypes = ProductUpdateType.values;

    final productRepository =
        await ref.read(productLocalRepositoryProvider.future);
    //if an error ocurrs it yields an error value -1
    try {
      for (int i = 0; i < productTypes.length; i++) {
        yield i / productTypes.length;

        final type = productTypes[i];
        final products = await bsApi.getProducts(
          auth: ProductRequestModel(
            merchantId: auth.merchantId,
            merchantPassword: auth.merchantPassword,
            serialNumber: auth.serialNumber,
            terminalId: auth.terminalId,
            productType: type,
          ),
        );

        await productRepository.saveMany(
          products.data!
              .map(
                ProductExtensions.fromModel,
              )
              .toList(),
        );
      }
    } catch (e) {
      yield -1;
    }
  }

  Future<void> _updateProductIndex(AuthData auth) async {
    final bsApi = ref.read<BsApi>(apiProvider);

    final productIndexRepository =
        await ref.read(productIndexLocalRepositoryProvider.future);

    final productIndex = await bsApi.getProductIndexByMerchant(
      auth: AuthorizedRequestModel(
        merchantId: auth.merchantId,
        serialNumber: auth.serialNumber,
        terminalId: auth.terminalId,
        merchantPassword: auth.merchantPassword,
      ),
    );

    await productIndexRepository.saveMany(
      productIndex.data!
          .map(
            ProductIndexExtensions.fromModel,
          )
          .toList(),
    );
  }

  Future<void> _updateProductGroups(AuthData auth) async {
    final bsApi = ref.read<BsApi>(apiProvider);

    final groupRepository =
        await ref.read(productGroupLocalRepositoryProvider.future);

    final groupers = await bsApi.getGroupers(
      auth: AuthorizedRequestModel(
        merchantId: auth.merchantId,
        serialNumber: auth.serialNumber,
        terminalId: auth.terminalId,
        merchantPassword: auth.merchantPassword,
      ),
    );

    await groupRepository.saveMany(
      groupers.data!
          .map(
            ProductGrouperExtensions.fromModel,
          )
          .toList(),
    );
  }

  Stream<double> _updateImages(int merchantId) async* {
    if (kIsWeb) {
      yield 1;
      return;
    }
    //if an error ocurrs it yields an error value -1
    try {
      final productRepository =
          await ref.read(productLocalRepositoryProvider.future);
      final products = await productRepository.getMany();

      final groupersRepository =
          await ref.read(productGroupLocalRepositoryProvider.future);
      final groupers = await groupersRepository.getMany();

      final carriers = await ref.read(getCarriersProvider.future);

      final totalImageProgress =
          products.length + groupers.length + carriers.length;
      var currentImageProgress = 0;

      log('PRODUCTS IMAGES\n');
      for (final product in products) {
        currentImageProgress++;
        yield currentImageProgress / totalImageProgress;

        final imageName = ImageUtils.getProductImageName(product.code);
        // Verify if the image exists
        final imageRepository =
            await ref.read(imageFileRepositoryProvider.future);
        final image = await imageRepository.getImageFile(imageName);
        final stats = await image?.stat();
        final size = stats?.size ?? 0;
        if (size == kImageNotAvailableSize) {
          log('${product.name} - ${product.code}');
        }
      }

      log('GROUPERS IMAGES\n');

      for (final grouper in groupers) {
        currentImageProgress++;
        yield currentImageProgress / totalImageProgress;
        final imageName = ImageUtils.getGrouperImageName(grouper.grouperId);
        // Verify if the image exists
        final imageRepository =
            await ref.read(imageFileRepositoryProvider.future);
        final image = await imageRepository.getImageFile(imageName);
        final stats = await image?.stat();
        final size = stats?.size ?? 0;

        if (size == kImageNotAvailableSize) {
          log('${grouper.name} - ${grouper.grouperId}');
        }
      }

      log('CARRIERS IMAGES \n');

      for (final carrier in carriers) {
        currentImageProgress++;
        yield currentImageProgress / totalImageProgress;
        final imageName = ImageUtils.getCarrierImageName(carrier.name);
        // Verify if the image exists
        final imageRepository =
            await ref.read(imageFileRepositoryProvider.future);
        final image = await imageRepository.getImageFile(imageName);
        final stats = await image?.stat();
        final size = stats?.size ?? 0;
        if (size == kImageNotAvailableSize) {
          log(carrier.name);
        }
      }
    } catch (e) {
      yield -1;
    }
  }
}

enum InitializationProcessEnum {
  error,
  auth,
  product,
  productGroups,
  productIndex,
  carrier,
  merchant,
  preferences,
  images,
  completed,
}

class InitializationState {
  const InitializationState({
    required this.process,
    this.processProgress,
  });

  final InitializationProcessEnum process;
  final double? processProgress;

  int get processed => process.index + 1;
  int get total => InitializationProcessEnum.values.length;
  bool get completed => process == InitializationProcessEnum.completed;
  bool get inProgress => processed < total;
  bool get hasError => process == InitializationProcessEnum.error;
}

// TODO: Remove this from here
@riverpod
Future<FinancialSummaryModel> newGetSalesSummary(
  NewGetSalesSummaryRef ref,
) async {
  final api = ref.read<BsApi>(apiProvider);
  final auth = await ref.read(authControllerProvider.future);
  final configuration = ref.watch(getConfigurationProvider);
  final result = await api.newGetSalesSummary(
    request: NewGetSalesSummaryModel(
      merchantId: auth.merchantId,
      merchantPassword: auth.merchantPassword,
      systemType: configuration.device.systemType,
      role: configuration.device.role,
    ),
  );
  return result.data!;
}
