import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:prepaid/src/common/dependencies.dart';
import 'package:prepaid/src/features/auth/presentation/controllers/auth_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'billing_service.g.dart';

@riverpod
Future<MerchantBillingInfoData> getMerchantBillingInfo(
  GetMerchantBillingInfoRef ref,
) async {
  final api = ref.watch<BsApi>(apiProvider);
  final auth = await ref.watch(authControllerProvider.future);

  final response = await api.getMerchantFinancialInfo(
    auth: AuthorizedRequestModel(
      merchantId: auth.merchantId,
      serialNumber: auth.serialNumber,
      terminalId: auth.terminalId,
      merchantPassword: auth.merchantPassword,
    ),
  );

  return response.data;
}
