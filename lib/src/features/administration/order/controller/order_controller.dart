// import 'package:blackstone_pos_api/blackstone_pos_api.dart';
// import 'package:prepaid/src/common/dependencies.dart';
// import 'package:prepaid/src/common/utils/device.dart';
// import 'package:prepaid/src/features/administration/application/merchant_service.dart';
// import 'package:prepaid/src/features/auth/presentation/controllers/auth_controller.dart';
// import 'package:prepaid/src/features/orders/controllers/quick_order_controller.dart';
// import 'package:prepaid/src/features/products/common/application/order_totals.dart';
// import 'package:prepaid/src/features/products/common/domain/pre_order_model.dart';
// import 'package:riverpod_annotation/riverpod_annotation.dart';

// part 'order_controller.g.dart';

// @riverpod
// class OrderController extends _$OrderController {
//   @override
//   FutureOr<void> build() async {
//     return;
//   }

//   Future<void> processOrder(
//     PreOrderRequestModel preOrder,
//   ) async {
//     final auth = await ref.read(authControllerProvider.future);

//     final isForDemo = auth.isUnauthenticated || auth.isDemo;

//     final tax = (await ref.read(merchantServiceProvider.future))?.tax ?? 0;

//     final totals = ProductTotals(
//       amount: isForDemo ? 0 : preOrder.amount,
//       tax: isForDemo ? 0 : tax,
//       fee: isForDemo ? 0 : preOrder.fees,
//       feeType: preOrder.feeType,
//     );

//     final order = AddOrderRequestModel(
//       merchantId: auth.merchantId.toString(),
//       terminalId: auth.terminalId.toString(),
//       orderDate: DateTime.now().toString(),
//       serialNumber: auth.serialNumber,
//       merchantPassword: auth.merchantPassword,
//       systemType: 'CloverPaid',
//       operatorName: auth.name,
//       fee: totals.feeTotal,
//       tax: totals.taxTotal,
//       amount: totals.amount,

//       // Product specific fields
//       productMainCode: preOrder.productMainCode,
//       phoneNumber: preOrder.phoneNumber,
//       accountNumber: preOrder.accountNumber,
//       purchaseId: preOrder.purchaseId,
//       vendorId: preOrder.vendorId,
//       accountEmail: preOrder.accountEmail,
//       requestKey: preOrder.requestKey,
//       accountPin: preOrder.accountPin,
//       licensePlate: preOrder.licensePlate,
//       paymentKeyWord: preOrder.paymentKeyWord,
//       altAccountNumber: preOrder.altAccountNumber,
//       addInfo1: preOrder.addInfo1,
//       addInfo2: preOrder.addInfo2,
//       customerName: preOrder.customerName,
//       senderName: preOrder.senderName,
//       senderAddress: preOrder.senderAddress,
//       countryCode: preOrder.countryCode,
//       zipCode: preOrder.zipCode,
//       senderPhoneNumber: preOrder.senderPhoneNumber,
//       hasSunPassDocuments: preOrder.hasSunPassDocuments,
//     );

//     final api = ref.read<BsApi>(apiProvider);

//     final results = await api.addOrder(order: order);

//     final device = ref.read(getDeviceProvider);

//     switch (device) {
//       case Device.Clover:
//         await ref
//             .read(quickOrderExecuteControllerProvider(results.ticket!).notifier)
//             .startPayment(totals.total);
//       case Device.Web:
//         await ref
//             .read(quickOrderExecuteControllerProvider(results.ticket!).notifier)
//             .showExecuteOrder();
//     }
//   }
// }
