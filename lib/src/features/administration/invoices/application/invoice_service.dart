import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:prepaid/src/common/dependencies.dart';
import 'package:prepaid/src/features/auth/presentation/controllers/auth_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'invoice_service.g.dart';

@riverpod
Future<MerchantInvoiceDataModel> getMerchantInvoices(
  GetMerchantInvoicesRef ref, {
  required DateTime startDate,
  required DateTime endDate,
}) async {
  final auth = await ref.watch(authControllerProvider.future);
  final api = ref.watch<BsApi>(apiProvider);

  final response = await api.getMerchantInvoices(
    range: InvoiceRequestModel(
      merchantId: auth.merchantId,
      terminalId: auth.terminalId,
      serialNumber: auth.serialNumber,
      merchantPassword: auth.merchantPassword,
      beginDate: startDate,
      endDate: endDate,
    ),
  );

  return response.data;
}

@riverpod
Future<MerchantInvoiceDataModel> getMerchantInvoicesDetails(
  GetMerchantInvoicesDetailsRef ref, {
  required DateTime startDate,
  required DateTime endDate,
  required int invoiceNumber,
}) async {
  final auth = await ref.watch(authControllerProvider.future);
  final api = ref.watch<BsApi>(apiProvider);

  final response = await api.getMerchantInvoiceDetails(
    invoice: InvoiceDetailsRequestModel(
      invoiceNumber: invoiceNumber,
      merchantId: auth.merchantId,
      terminalId: auth.terminalId,
      serialNumber: auth.serialNumber,
      merchantPassword: auth.merchantPassword,
      beginDate: startDate,
      endDate: endDate,
    ),
  );

  return response.data;
}
