import 'package:blackstone_pos_api/blackstone_pos_api.dart';

class ProductIndex {
  ProductIndex({
    required this.index,
    required this.productName,
    required this.productCode,
  });

  final int index;
  final String productName;
  final String productCode;
}

extension ProductIndexExtensions on ProductIndex {
  // To ProductModel
  ProductIndexModel get asModel => ProductIndexModel(
        index: index,
        productName: productName,
        productCode: productCode,
      );

  // from ProductModel
  static ProductIndex fromModel(ProductIndexModel model) => ProductIndex(
        index: model.index,
        productName: model.productName,
        productCode: model.productCode,
      );
}
