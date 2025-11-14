import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:prepaid/src/common/dependencies.dart';
import 'package:prepaid/src/features/auth/presentation/controllers/auth_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'send_email_service.g.dart';

@riverpod
class SendEmailService extends _$SendEmailService {
  @override
  Future<bool?> build() async {
    return null;
  }

  Future<void> sendEmail({
    required String to,
    required String subject,
    required String body,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final api = ref.watch<BsApi>(apiProvider);
      final auth = await ref.watch(authControllerProvider.future);

      final EmailRequestModel email = EmailRequestModel(
        serialNumber: auth.serialNumber,
        to: to,
        subject: subject,
        body: body,
        cc: null,
      );

      final response = await api.postSendEmail(email: email);
      return response.status == 200;
    });
  }
}
