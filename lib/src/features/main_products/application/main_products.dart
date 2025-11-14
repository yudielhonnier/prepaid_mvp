import 'package:blackstone_pos_api/blackstone_pos_api.dart';

abstract class MainProductsInterface {
  Future<ProductsForMerchantResponseModel> getMainProducts();
}
