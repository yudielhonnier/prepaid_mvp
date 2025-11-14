import 'package:prepaid/src/common/configuration/configuration.dart';
import 'package:prepaid/src/common/local/dependencies.dart';
import 'package:prepaid/src/common/models/merchant.dart';
import 'package:prepaid/src/features/initialization/initialization_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'merchant_service.g.dart';

@riverpod
class MerchantService extends _$MerchantService {
  @override
  Future<Merchant?> build() async {
    await ref.watch(initializationServiceProvider.future);
    final repo = await ref.watch(merchantLocalRepositoryProvider.future);
    return repo.get();
  }
}

@Riverpod(keepAlive: true)
class GetMerchantService extends _$GetMerchantService {
  @override
  Future<Merchant?> build() async {
    final repo = await ref.watch(merchantLocalRepositoryProvider.future);
    return repo.get();
  }

  Future<void> toggleAllowExecuteMode() async {
    final repo = await ref.read(merchantLocalRepositoryProvider.future);

    await update((state) async {
      if (state != null) {
        final mechant = Merchant(
          merchantId: state.merchantId,
          terminalId: state.terminalId,
          canReleaseOrders: state.canReleaseOrders,
          tax: state.tax,
          //toggle the value of allowExecutionOnlyMode
          allowExecutionOnlyMode: !state.allowExecutionOnlyMode,
        );
        await repo.save(mechant);
        return state = mechant;
      }
      return null;
    });
  }
}

@Riverpod(keepAlive: true)
class ShowExecutionOnlyMode extends _$ShowExecutionOnlyMode {
  @override
  Future<bool> build() async {
    final configuration = ref.watch(getConfigurationProvider);
    final merchantAsync = ref.watch(getMerchantServiceProvider);
    final merchantAllowExecution =
        merchantAsync.value?.allowExecutionOnlyMode ?? false;

    final showExecutionOnlyMode =
        configuration.executionOnlyMode.defaultValue && merchantAllowExecution;

    return merchantAsync.value != null
        ? showExecutionOnlyMode
        : await Future.delayed(
            const Duration(seconds: 2),
            () => showExecutionOnlyMode,
          );
  }
}
