// ignore_for_file: dead_code

import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:prepaid/src/common/configuration/configuration.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'main_products_service.g.dart';

@Riverpod(keepAlive: true)
class MainProductsService extends _$MainProductsService {
  @override
  Future<ProductsForMerchantResponseModel> build() async {
    final configuration = ref.watch(getConfigurationProvider);
    return configuration.services.mainProducts.getMainProducts();
  }
}
