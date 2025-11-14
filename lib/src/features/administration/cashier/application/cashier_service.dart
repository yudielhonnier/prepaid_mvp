import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:prepaid/src/common/configuration/configuration.dart';
import 'package:prepaid/src/common/dependencies.dart';
import 'package:prepaid/src/features/auth/presentation/controllers/auth_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'cashier_service.g.dart';

@riverpod
Future<List<CashierModel>> getallcashiers(
  GetallcashiersRef ref,
) async {
  final api = ref.watch<BsApi>(apiProvider);
  final auth = await ref.read(authControllerProvider.future);
  final configuration = ref.watch(getConfigurationProvider);
  final response = await api.getallcashiers(
    request: GetSettingsModel(
      merchantId: auth.merchantId,
      merchantPassword: auth.merchantPassword,
      systemType: configuration.device.systemType,
    ),
  );
  return response.data ?? [];
}

@riverpod
class CashierCrud extends _$CashierCrud {
  @override
  bool build() {
    return false;
  }

  Future<void> createOrUpdate(
    AddCashierModel model,
    bool isCreate,
    void Function() callback,
  ) async {
    state = true;
    final api = ref.read(apiProvider);
    final auth = await ref.read(authControllerProvider.future);
    final configuration = ref.watch(getConfigurationProvider);
    try {
      isCreate
          ? await api.addcashier(
              request: model
                ..merchantId = auth.merchantId
                ..merchantPassword = auth.merchantPassword
                ..systemType = configuration.device.systemType,
            )
          : await api.updatecashier(
              request: model
                ..merchantId = auth.merchantId
                ..merchantPassword = auth.merchantPassword
                ..systemType = configuration.device.systemType,
            );
      callback.call();
    } catch (_) {
    } finally {
      state = false;
    }
  }

  Future<void> delete(int id, void Function() callback) async {
    state = true;
    final api = ref.read(apiProvider);
    final auth = await ref.read(authControllerProvider.future);
    final configuration = ref.watch(getConfigurationProvider);
    try {
      await api.deletecashier(
        request: AddCashierModel()
          ..id = id
          ..merchantId = auth.merchantId
          ..merchantPassword = auth.merchantPassword
          ..systemType = configuration.device.systemType,
      );
      callback.call();
    } catch (_) {
    } finally {
      state = false;
    }
  }
}
