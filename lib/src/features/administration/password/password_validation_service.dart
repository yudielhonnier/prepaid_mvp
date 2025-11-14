import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:prepaid/src/common/configuration/configuration.dart';
import 'package:prepaid/src/common/dependencies.dart';
import 'package:prepaid/src/common/local/dependencies.dart';
import 'package:prepaid/src/common/models/lock_access_model.dart';
import 'package:prepaid/src/features/auth/presentation/controllers/auth_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'password_validation_service.g.dart';

@riverpod
class PasswordValidationService extends _$PasswordValidationService {
  @override
  Future<bool?> build() async {
    final configuration = ref.watch(getConfigurationProvider);
    // Let this code be a reminder of the importance of being explicit for web.
    if (configuration.device.dontNeedPasswordValidation) return true;
    final repo = await ref.read(lockAccessLocalRepositoryProvider.future);
    final lockAccess = await repo.get();
    return !(lockAccess?.isLocked ?? true);
  }

  Future<void> unlock() async {
    final repo = await ref.read(lockAccessLocalRepositoryProvider.future);
    try {
      await repo.save(LockAccessModel(isLocked: false));
      state = const AsyncValue.data(true);
    } catch (_) {}
  }

  Future<void> lock() async {
    final repo = await ref.read(lockAccessLocalRepositoryProvider.future);
    try {
      await repo.save(LockAccessModel(isLocked: true));
      state = const AsyncValue.data(false);
    } catch (_) {}
  }

  Future<void> verifyPassword(String password) async {
    state = const AsyncValue.loading();

    state = await AsyncValue.guard(() async {
      final auth = await ref.watch(authControllerProvider.future);
      final api = ref.watch<BsApi>(apiProvider);

      // if the password is invalid, an exception will be thrown, yeah... not nice :(
      final response = await api.validatePasswordBySerial(
        password: PasswordRequestModel(
          serialNumber: auth.serialNumber,
          merchantPassword: password,
        ),
      );

      final status = response.status;

      if (status == 200) {
        final repo = await ref.read(lockAccessLocalRepositoryProvider.future);
        await repo.save(LockAccessModel(isLocked: false));
      }

      return status == 200;
    });
  }
}
