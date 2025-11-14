import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:flutter/widgets.dart';
import 'package:prepaid/src/common/models/product.dart';
import 'package:prepaid/src/common/routing/routes.dart';

extension ProductActionExtension on Product {
  void goToFormPage(BuildContext context) {
    switch (categoryId) {
      case ProductCategory.BillPaymentToll:
        TollFormRoute(code: code).push(context);
      case ProductCategory.PrepaidOthers:
        PrepaidCardsFormRoute(code: code).push(context);
      case ProductCategory.PrepaidPhoneCard:
        PrepaidCardsFormRoute(code: code).push(context);
      case ProductCategory.PrepaidPinless:
        PrepaidCardsFormRoute(code: code).push(context);
      case ProductCategory.WirelessInternationalRecharge:
        InternationalFormRoute(code: code).push(context);
      case ProductCategory.WirelessNationalRecharge:
        WirelessFormRoute(code: code).push(context);
    }
  }
}
