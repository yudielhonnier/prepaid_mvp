import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:intl/intl.dart';
import 'package:prepaid/src/common/dependencies.dart';
import 'package:prepaid/src/features/auth/presentation/controllers/auth_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sales_report_service.g.dart';

@riverpod
Future<String?> getSalesReport(
  GetSalesReportRef ref, {
  required DateTime startDate,
  required DateTime endDate,
  required DateTypeEnum dateType,
}) async {
  final auth = await ref.watch(authControllerProvider.future);
  final api = ref.watch<BsApi>(apiProvider);
  final dataFormat = DateFormat('MMMM dd, yyyy');
  final response = await api.getSalesReport(
    body: ReportSalesRequestModel(
      serialNumber: auth.serialNumber,
      merchantId: auth.merchantId,
      merchantPassword: auth.merchantPassword,
      terminalId: auth.terminalId,
      startDate: dataFormat.format(startDate),
      endDate: dataFormat.format(endDate),
      dateType: dateType,
      cashier: null,
    ),
  );

  return response.ticket?.replaceAll('^', '\n') ?? response.errorMessage;
}
