import 'dart:convert';
import 'dart:typed_data';

import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:intl/intl.dart';
import 'package:prepaid/src/common/configuration/configuration.dart';
import 'package:prepaid/src/common/dependencies.dart';
import 'package:prepaid/src/common/models/order_model.dart';
import 'package:prepaid/src/features/auth/presentation/controllers/auth_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:universal_html/html.dart' as html;

part 'order_service.g.dart';

@riverpod
class OrderFilterP extends _$OrderFilterP {
  @override
  OrderFilterModel build() {
    final now = DateTime.now();

    final auth = ref.watch(authControllerProvider).value;

    return OrderFilterModel(
      startDate: now.subtract(const Duration(days: 7)),
      endDate: now,
      productCategory: 'All',
      cashierName: auth?.isMerchant ?? true ? 'All' : auth?.name,
    );
  }

  void update(
    OrderFilterModel model,
  ) =>
      state = model.copyWith();

  void today() {
    final now = DateTime.now();
    state = state.copyWith(startDate: now, endDate: now);
  }
}

@riverpod
class SendEmailOrder extends _$SendEmailOrder {
  @override
  bool build() {
    return false;
  }

  Future<void> sendEmail(
    String email, {
    required void Function() onSuccess,
    required void Function() onError,
  }) async {
    state = true;
    final api = ref.read(apiProvider);
    final auth = await ref.read(authControllerProvider.future);
    final configuration = ref.watch(getConfigurationProvider);
    final filter = ref.read(orderFilterPProvider);
    try {
      await api.sendEmailOrder(
        request: SendEmailOrderModel(
          startDate: filter.startDate,
          endDate: filter.endDate,
          cashierName: filter.cashierName == 'All' ? null : filter.cashierName,
          productCategory:
              filter.productCategory == 'All' ? null : filter.productCategory,
          email: email,
          merchantId: auth.merchantId,
          merchantPassword: auth.merchantPassword,
          systemType: configuration.device.systemType,
        ),
      );
      onSuccess.call();
    } catch (_) {
      onError.call();
    } finally {
      state = false;
    }
  }
}

@riverpod
Future<GetAllOrdersToExportResponseModel> getAllOrdersToExport(
  GetAllOrdersToExportRef ref,
) async {
  final api = ref.watch(apiProvider);
  final auth = await ref.watch(authControllerProvider.future);
  final configuration = ref.watch(getConfigurationProvider);
  final filter = ref.watch(orderFilterPProvider);
  final response = await api.ordersToExport(
    request: ExportOrderModel(
      startDate: filter.startDate,
      endDate: filter.endDate,
      cashierName: filter.cashierName == 'All' ? null : filter.cashierName,
      productCategory:
          filter.productCategory == 'All' ? null : filter.productCategory,
      merchantId: auth.merchantId,
      merchantPassword: auth.merchantPassword,
      systemType: configuration.device.systemType,
    ),
  );
  return response;
}

@riverpod
class ExportOrder extends _$ExportOrder {
  @override
  bool build() {
    return false;
  }

  Future<void> export(
    void Function(GetAllOrdersToExportResponseModel) callBack,
  ) async {
    state = true;
    try {
      final results = await ref.read(getAllOrdersToExportProvider.future);
      callBack.call(results);
    } catch (_) {
    } finally {
      state = false;
    }
  }

  String _convertToCsv(List<ExportResponseModel> orders) {
    final List<String> rows = [];
    // Agrega la cabecera
    rows.add('DateTime,OrderNumber,Account,Product,Amount,Refunded,Cashier');

    // Agrega las filas de datos
    for (final order in orders) {
      rows.add(
        '${order.dateTime},${order.orderNumber},${order.phoneNumber},${order.product},${order.amount},${order.refunded},${order.cashier}',
      );
    }

    return rows.join('\n');
  }

  String _formatDateTime(DateTime dateTime) {
    final formatter = DateFormat('MMddyyyy');
    return formatter.format(dateTime);
  }

  Future<void> createCsvAndDownload(List<ExportResponseModel> orders) async {
    final filter = ref.read(orderFilterPProvider);
    final to = _formatDateTime(filter.startDate);
    final from = _formatDateTime(filter.endDate);
    final String csvData = _convertToCsv(orders);
    final Uint8List bytes = Uint8List.fromList(utf8.encode(csvData));
    final blob = html.Blob([bytes], 'text/csv');
    final url = html.Url.createObjectUrlFromBlob(blob);

    html.AnchorElement(href: url)
      ..setAttribute('download', 'orders-from-$from-to-$to.csv')
      ..click();

    html.Url.revokeObjectUrl(url);
  }
}

@riverpod
Future<GetAllOrdersResponseModel> getallorders(
  GetallordersRef ref, {
  int page = 1,
}) async {
  final api = ref.watch<BsApi>(apiProvider);
  final auth = await ref.read(authControllerProvider.future);
  final configuration = ref.watch(getConfigurationProvider);
  final filter = ref.read(orderFilterPProvider);

  final response = await api.getallorders(
    request: GetAllOrdersModel(
      merchantId: auth.merchantId,
      merchantPassword: auth.merchantPassword,
      serialNumber: auth.serialNumber,
      terminalId: auth.terminalId,
      systemType: configuration.device.systemType,
      startDate: filter.startDate,
      endDate: filter.endDate,
      productCategory:
          filter.productCategory == 'All' ? null : filter.productCategory,
      cashierName: filter.cashierName == 'All' ? null : filter.cashierName,
      pageNumber: page,
      pageSize: 10,
    ),
  );
  return response;
}

@riverpod
Future<SummaryDataModel> getallorderssummary(GetallorderssummaryRef ref) async {
  final api = ref.read<BsApi>(apiProvider);
  final auth = await ref.read(authControllerProvider.future);
  final configuration = ref.watch(getConfigurationProvider);
  final filter = ref.read(orderFilterPProvider);

  final response = await api.getAllOrdersSummary(
    request: GetAllOrdersSummaryModel(
      merchantId: auth.merchantId,
      merchantPassword: auth.merchantPassword,
      systemType: configuration.device.systemType,
      startDate: filter.startDate,
      endDate: filter.endDate,
      productCategory:
          filter.productCategory == 'All' ? null : filter.productCategory,
      cashierName: filter.cashierName == 'All' ? null : filter.cashierName,
    ),
  );
  return response.data!;
}

@riverpod
Future<List<OrderDetails>> getAllOrdersPending(
  GetAllOrdersPendingRef ref, {
  int page = 1,
}) async {
  final api = ref.read<BsApi>(apiProvider);
  final auth = await ref.read(authControllerProvider.future);
  final configuration = ref.watch(getConfigurationProvider);

  final response = await api.pending(
    request: PendingModel(
      merchantId: auth.merchantId,
      merchantPassword: auth.merchantPassword,
      systemType: configuration.device.systemType,
      terminalId: auth.terminalId.toString(),
      startDate: DateTime.now(),
      endDate: DateTime.now(),
      pageNumber: page,
      //todo: modify pageSize
      pageSize: 100000,
      productCategory: 'All',
      cashierName: 'All',
      softwareVersion: '0.0.0',
    ),
  );

  return response;
}

@riverpod
class RefundOrder extends _$RefundOrder {
  @override
  bool build(int id) {
    return false;
  }

  Future<void> refund(
    int orderId, {
    required void Function() onSuccess,
    required void Function() onError,
  }) async {
    state = true;
    final api = ref.read(apiProvider);
    final auth = await ref.read(authControllerProvider.future);
    final configuration = ref.watch(getConfigurationProvider);
    try {
      await api.refundOrder(
        request: RefundModel(
          merchantId: auth.merchantId,
          merchantPassword: auth.merchantPassword,
          serialNumber: auth.serialNumber,
          terminalId: auth.terminalId,
          systemType: configuration.device.systemType,
          orderId: orderId,
        ),
      );
      onSuccess.call();
    } catch (_) {
      onError.call();
    } finally {
      state = false;
    }
  }
}

@riverpod
Future<OrderModel> sendOrResendOrder(
  SendOrResendOrderRef ref,
  int orderId,
) async {
  final api = ref.read<BsApi>(apiProvider);
  final auth = await ref.read(authControllerProvider.future);
  final configuration = ref.watch(getConfigurationProvider);

  final response = await api.resendOrder(
    request: RefundModel(
      merchantId: auth.merchantId,
      merchantPassword: auth.merchantPassword,
      serialNumber: auth.serialNumber,
      terminalId: auth.terminalId,
      systemType: configuration.device.systemType,
      orderId: orderId,
    ),
  );
  return response.data!;
}

@riverpod
class ResendOrder extends _$ResendOrder {
  @override
  bool build(int operation) {
    return false;
  }

  Future<void> sendAsSms(
    String phone,
    int orderId,
    void Function() callBack,
  ) async {
    state = true;
    final api = ref.read(apiProvider);
    final auth = await ref.read(authControllerProvider.future);
    final configuration = ref.watch(getConfigurationProvider);
    final order = await ref.read(sendOrResendOrderProvider(orderId).future);
    try {
      await api.sendSMS(
        phoneNumber: phone,
        productName: order.productName,
        productCountry: order.productCountry,
        carrierName: order.carrierName,
        receiptPhoneNumber: order.phoneNumber,
        orderNumber: order.orderNumber,
        merchantName: order.merchantName,
        merchantPhoneNumber: order.merchantPhoneNumber,
        cashierName: order.cashierName,
        merchantAddress: order.merchantAddress,
        orderDate: order.orderDate?.toIso8601String(),
        amount: order.amount,
        fee: order.fee,
        tax: order.tax,
        total: order.total,
        merchantId: auth.merchantId,
        merchantPassword: auth.merchantPassword,
        systemType: configuration.device.systemType,
      );
      callBack.call();
    } catch (_) {
    } finally {
      state = false;
    }
  }

  Future<void> sendAsEmail(
    String email,
    int orderId,
    void Function() callBack,
  ) async {
    state = true;
    final api = ref.read(apiProvider);
    final auth = await ref.read(authControllerProvider.future);
    final configuration = ref.watch(getConfigurationProvider);
    final order = await ref.read(sendOrResendOrderProvider(orderId).future);
    try {
      await api.sendEmail(
        email: email,
        productName: order.productName,
        productCountry: order.productCountry,
        carrierName: order.carrierName,
        phoneNumber: order.phoneNumber,
        orderNumber: order.orderNumber,
        merchantName: order.merchantName,
        merchantPhoneNumber: order.merchantPhoneNumber,
        cashierName: order.cashierName,
        merchantAddress: order.merchantAddress,
        orderDate: order.orderDate?.toIso8601String(),
        amount: order.amount,
        fee: order.fee,
        tax: order.tax,
        total: order.total,
        merchantId: auth.merchantId,
        merchantPassword: auth.merchantPassword,
        systemType: configuration.device.systemType,
      );
      callBack.call();
    } catch (_) {
    } finally {
      state = false;
    }
  }
}

@riverpod
class TermsController extends _$TermsController {
  @override
  bool build() {
    return true;
  }

  void toggle() {
    state = !state;
  }
}
