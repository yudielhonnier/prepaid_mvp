import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:prepaid/src/common/models/carrier.dart';
import 'package:prepaid/src/features/products/common/application/product_services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'carrier_services.g.dart';

@Riverpod(keepAlive: true)
Future<List<Carrier>> getCarriers(GetCarriersRef ref) async {
  final products = await ref.watch(getProductsProvider.future);
  final carriersFromProducts = products
      .map(
        (e) => Carrier(
          name: e.carrierName,
        ),
      )
      .toSet();

  return carriersFromProducts.toList();
}

@Riverpod(keepAlive: true)
Future<List<Carrier>> getCarriersBy(
  GetCarriersByRef ref, {
  String? pattern,
  ProductCategory? category,
  ProductType? type,
}) async {
  final products = await ref.watch(
    getProductsByProvider(
      category: category,
      type: type,
    ).future,
  );

  final carriers = products
      .map(
        (e) => Carrier(
          name: e.carrierName,
        ),
      )
      .toSet();

  final filteredCarriers = carriers.where((carrier) {
    bool passed = true;
    if (pattern != null && pattern.isNotEmpty) {
      passed &= carrier.name.toLowerCase().contains(pattern.toLowerCase());
    }

    return passed;
  });

  return filteredCarriers.toList();
}
