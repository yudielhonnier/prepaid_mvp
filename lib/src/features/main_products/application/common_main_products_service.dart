import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/src/features/main_products/application/main_products.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'common_main_products_service.g.dart';

@riverpod
CommonMainProducts commonMainProducts(CommonMainProductsRef ref) {
  return CommonMainProducts(ref);
}

class CommonMainProducts extends MainProductsInterface {
  CommonMainProducts(this.ref);

  final Ref ref;
  @override
  Future<ProductsForMerchantResponseModel> getMainProducts() async {
    return Future.value(
      ProductsForMerchantResponseModel(
        data: [
          'wireless',
          'international',
          'prepaidOthers',
          'billpayment',
          'sunPass',
        ],
        count: 0,
        errorMessage: '',
        status: 0,
        updateNeeded: null,
      ),
    );
  }
}
