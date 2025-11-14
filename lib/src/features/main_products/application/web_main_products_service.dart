import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/src/common/dependencies.dart';
import 'package:prepaid/src/features/auth/presentation/controllers/auth_controller.dart';
import 'package:prepaid/src/features/main_products/application/main_products.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'web_main_products_service.g.dart';

@riverpod
WebMainProducts webMainProducts(WebMainProductsRef ref) {
  return WebMainProducts(ref);
}

class WebMainProducts extends MainProductsInterface {
  WebMainProducts(this.ref);

  final Ref ref;
  @override
  Future<ProductsForMerchantResponseModel> getMainProducts() async {
    final api = ref.watch<BsApi>(apiProvider);
    final authRequest = await ref.read(authControllerProvider.future);
    // if (authRequest == null) {
    //   return ProductsForMerchantResponseModel(
    //     data: [],
    //     count: 0,
    //     errorMessage: '',
    //     status: 0,
    //     updateNeeded: null,
    //   );
    // }

    return api.getPosMainProducts(
      auth: AuthRequestModel(
        merchantId: authRequest.merchantId.toString(),
        merchantPassword: authRequest.merchantPassword,
      ),
    );
  }
}
