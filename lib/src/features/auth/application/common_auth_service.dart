import 'dart:convert';

import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/src/common/dependencies.dart';
import 'package:prepaid/src/common/local/implementations/drift/database.dart';
import 'package:prepaid/src/common/local/implementations/drift/dependencies.dart';
import 'package:prepaid/src/common/utils/contants.dart';
import 'package:prepaid/src/features/auth/application/auth_service.dart';
import 'package:prepaid/src/features/auth/domain/auth_models.dart';
import 'package:prepaid/src/features/initialization/initialization_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'common_auth_service.g.dart';

@Riverpod(keepAlive: true)
CommonAuthService commonAuthService(CommonAuthServiceRef ref) {
  return CommonAuthService(ref);
}

class CommonAuthService implements AuthInterface {
  CommonAuthService(this.ref);

  final Ref ref;

  @override
  Future<AuthData> restore() async {
    if (kDebugMode && DevEnvConf.auth == AuthDevEnvConf.Demo) {
      return AuthDataWeb(
        merchantId: 834,
        isMerchant: true,
        name: 'Demo',
        merchantPassword:
            '6866716ad9d4ece77737a882c762bfbd9a3ba0b507844b5b9e275fbd0785a9872b489d019404523e85da930e0a5f5306b859cba2e28cf11253760fe5ba5f3d01',
      );
    }
    final repo = await ref.read(authNewLocalRepositoryProvider.future);
    final authModel = await repo.getAuth();

    if (authModel == null) {
      return logout();
    }
    return AuthDataWeb(
      merchantId: authModel.merchantId,
      merchantPassword: authModel.merchantPassword,
      name: authModel.name,
      isMerchant: authModel.isMerchant,
    );
  }

  @override
  Future<AuthData> login({
    required String merchantId,
    required String password,
  }) async {
    await deleteLocalData();
    final repo = await ref.read(authNewLocalRepositoryProvider.future);
    final model = LoginNewModel(
      merchantId: merchantId,
      merchantPassword: PasswordUtils.generateSHA512String(password),
    );

    final response = await ref.read(apiProvider).loginNew(
          request: LoginNewModel(
            merchantId: merchantId,
            merchantPassword: model.merchantPassword,
          ),
        );

    if (response.status != 200) {
      throw Exception(response.errorMessage);
    }

    // Save the auth data to local storage
    await repo.saveAuth(
      AuthNewDriftModelData(
        id: 0,
        merchantId: response.merchantId,
        merchantPassword: response.merchantPassword,
        isMerchant: response.isMerchant,
        name: response.name,
      ),
    );

    return AuthDataWeb(
      merchantId: response.merchantId,
      merchantPassword: response.merchantPassword,
      name: response.name,
      isMerchant: response.isMerchant,
    );
  }

  @override
  Future<AuthData> logout() async {
    await deleteLocalData();
    final repo = await ref.read(authNewLocalRepositoryProvider.future);
    await repo.deleteAuth();
    return AuthDataWeb(
      merchantId: -1,
      merchantPassword: '',
      name: null,
      isMerchant: false,
    );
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
}

class PasswordUtils {
  static String generateSHA512String(String inputString) {
    final bytes = utf8.encode(inputString);
    final hash = sha512.convert(Uint8List.fromList(bytes));
    return _getStringFromHash(hash.bytes);
  }

  static String _getStringFromHash(List<int> hash) {
    final result = StringBuffer();
    for (final t in hash) {
      result.write(t.toRadixString(16).padLeft(2, '0'));
    }
    return result.toString();
  }
}
