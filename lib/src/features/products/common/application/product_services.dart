import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:prepaid/src/common/local/dependencies.dart';
import 'package:prepaid/src/common/models/product.dart';
import 'package:prepaid/src/features/initialization/initialization_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'product_services.g.dart';

@Riverpod(keepAlive: true)
Future<List<Product>> getProducts(GetProductsRef ref) async {
  final productRepo = await ref.watch(productLocalRepositoryProvider.future);
  final products = await productRepo.getMany();
  return products;
}

@Riverpod(keepAlive: true)
Future<Product> getProduct(GetProductRef ref, String code) async {
  final productRepo = await ref.watch(productLocalRepositoryProvider.future);
  final products = await productRepo.getMany();
  return products.firstWhere((product) => product.code == code);
}

@Riverpod(keepAlive: true)
Future<List<Product>> getProductsBy(
  GetProductsByRef ref, {
  String? pattern,
  int? groupId,
  ProductType? type,
  ProductCategory? category,
  String? countryCode,
  String? countryCode3,
  String? carrierName,
}) async {
  final products = await ref.watch(getProductsProvider.future);
  final filteredProducts = products.where((product) {
    bool passed = true;
    if (pattern != null && pattern.isNotEmpty) {
      passed &= product.name.toLowerCase().contains(pattern.toLowerCase());
    }
    if (groupId != null) {
      passed &= product.grouperId == groupId;
    }
    if (type != null) {
      passed &= product.typeId == type;
    }
    if (category != null) {
      passed &= product.categoryId == category;
    }
    if (countryCode != null) {
      passed &= product.countryCode == countryCode;
    }
    if (countryCode3 != null) {
      passed &= product.countryCode3 == countryCode3;
    }
    if (carrierName != null) {
      passed &= product.carrierName == carrierName;
    }
    return passed;
  });

  return filteredProducts.toList();
}

@Riverpod(keepAlive: true)
Future<List<Product>> getTopSellingProduct(GetTopSellingProductRef ref) async {
  final initStats = ref.watch(initializationServiceProvider);
  if (initStats.value == null || !initStats.value!.completed) {
    return [];
  }

  final products = await ref.watch(getProductsProvider.future);
  final productIndexRepo =
      await ref.watch(productIndexLocalRepositoryProvider.future);
  final indexes = await productIndexRepo.getMany();
  indexes.sort((a, b) => b.index.compareTo(a.index));

  final List<Product> topSellingProduct = indexes
      .map((productIndex) {
        try {
          final product = products.firstWhere(
            (product) => product.code == productIndex.productCode,
          );
          return product;
        } catch (e) {
          return null;
        }
      })
      .where((element) => element != null)
      .map((e) => e!)
      .toList();

  return topSellingProduct;
}
