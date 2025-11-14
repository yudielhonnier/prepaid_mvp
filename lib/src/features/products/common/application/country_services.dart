import 'package:prepaid/src/common/models/country.dart';
import 'package:prepaid/src/features/products/common/application/grouper_services.dart';
import 'package:prepaid/src/features/products/common/application/product_services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'country_services.g.dart';

@Riverpod(keepAlive: true)
Future<List<Country>> getCountries(GetCountriesRef ref) async {
  // Get countries from products
  final products = await ref.watch(getProductsProvider.future);
  final countryFromProducts = products
      .map(
        (e) => Country(
          code3: e.countryCode3,
          name: e.country,
        ),
      )
      .toSet();

  // Get countries from groupers
  final groupers = await ref.watch(getProductGroupersProvider.future);
  final countryFromGroupers = groupers
      .map(
        (e) => Country(
          code3: e.countryCode3,
          name: e.countryName,
        ),
      )
      .toSet();

  return {...countryFromProducts, ...countryFromGroupers}.toList();
}

@Riverpod(keepAlive: true)
Future<List<Country>> getCountriesBy(
  GetCountriesByRef ref, {
  String? pattern,
  String? countryCode3,
}) async {
  final countries = await ref.watch(getCountriesProvider.future);

  final filteredCountries = countries.where((country) {
    bool passed = true;
    if (pattern != null && pattern.isNotEmpty) {
      passed &= country.name.toLowerCase().contains(pattern.toLowerCase());
    }

    if (countryCode3 != null) {
      passed &= country.code3 == countryCode3;
    }
    return passed;
  });

  return filteredCountries.toList();
}
