import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:prepaid/src/common/dependencies.dart';
import 'package:prepaid/src/features/auth/presentation/controllers/auth_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'bill_registration_service.g.dart';

bool isBillPaymentMerchantRegistered = false;
@Riverpod(keepAlive: true)
Future<BillpaymentStatusEnum> getBillpaymentMerchantStatus(
  GetBillpaymentMerchantStatusRef ref,
) async {
  final api = ref.watch<BsApi>(apiProvider);
  final auth = await ref.watch(authControllerProvider.future);
  final response = await api.getBillPaymentStatus(
    auth: AuthorizedRequestModel(
      merchantId: auth.merchantId,
      serialNumber: auth.serialNumber,
      terminalId: auth.terminalId,
      merchantPassword: auth.merchantPassword,
    ),
  );

  return response.data!.status;
}

@riverpod
class BillPaymentMerchantRegistrationController
    extends _$BillPaymentMerchantRegistrationController {
  @override
  Future<String?> build() async {
    return null;
  }

  Future register(String ssn) async {
    state = const AsyncValue.loading();
    ref.invalidate(getBillpaymentMerchantStatusProvider);

    state = await AsyncValue.guard(
      () async {
        final api = ref.read<BsApi>(apiProvider);
        final auth = await ref.read(authControllerProvider.future);
        final _ = await api.startBillPaymentApplication(
          application: BillpaymentRegistrationRequestModel(
            merchantId: auth.merchantId,
            serialNumber: auth.serialNumber,
            terminalId: auth.terminalId,
            merchantPassword: auth.merchantPassword,
            socialSecurityNumber: ssn,
          ),
        );
        ref.invalidate(getBillpaymentMerchantStatusProvider);
        return null;
      },
    );
  }
}
