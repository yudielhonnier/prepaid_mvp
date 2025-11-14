import 'package:prepaid/src/common/configuration/configuration.dart';
import 'package:prepaid/src/features/auth/domain/auth_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_controller.g.dart';

@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  @override
  FutureOr<AuthData> build() async {
    final configuration = ref.watch(getConfigurationProvider);
    return configuration.services.auth.restore();
  }

  // Only for web login, not needed for clover
  Future<void> login({
    required String merchantId,
    required String password,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final configuration = ref.watch(getConfigurationProvider);
      return await configuration.services.auth
          .login(merchantId: merchantId, password: password);
    });
  }

  // Only for web logout, not needed for clover
  Future<void> logout() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final configuration = ref.watch(getConfigurationProvider);
      return await configuration.services.auth.logout();
    });
  }
}
