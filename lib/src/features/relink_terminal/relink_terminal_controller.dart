import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:prepaid/src/common/dependencies.dart';
import 'package:prepaid/src/common/routing/router.dart';
import 'package:prepaid/src/common/routing/routes.dart';
import 'package:prepaid/src/features/administration/serial_number/serial_number_service.dart';
import 'package:prepaid/src/features/auth/application/common_auth_service.dart';
import 'package:prepaid/src/features/auth/presentation/controllers/auth_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'relink_terminal_controller.g.dart';

@riverpod
class RelinkTerminalController extends _$RelinkTerminalController {
  @override
  FutureOr<void> build() {}

  Future<void> relinkTerminal(
    String merchantId,
    String merchantPassword,
  ) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final api = ref.read(apiProvider);
      final serialNumber = await ref.read(serialNumberProvider.future);
      final password = PasswordUtils.generateSHA512String(merchantPassword);
      final result = await api.addSerialNumber(
        request: AddSerialNumberModel(
          merchantId: merchantId.trim(),
          merchantPassword: password,
          serialNumber: serialNumber,
        ),
      );

      if (result.status == 200) {
        final navigator = ref.read(routerProvider);
        ref.invalidate(authControllerProvider);
        navigator.go(const HomeRoute().location);
      } else {
        throw Exception(result.errorMessage);
      }
    });
  }
}
