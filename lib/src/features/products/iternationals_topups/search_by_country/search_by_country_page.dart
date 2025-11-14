import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:circle_flags/circle_flags.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phone_form_field/l10n/generated/phone_field_localization_en.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/routing/routes.dart';
import 'package:prepaid/src/common/widgets/service_error_widget.dart';
import 'package:prepaid/src/features/products/common/application/product_services.dart';
import 'package:prepaid/src/features/products/common/presentation/grid_layout_views.dart';
import 'package:prepaid/src/features/products/common/utils/product_universal_action.dart';
import 'package:prepaid/src/features/products/iternationals_topups/search_by_country/search_by_country_form.dart';
import 'package:prepaid/src/features/products/iternationals_topups/search_by_country/search_delegate.dart';
import 'package:reactive_phone_form_field/reactive_phone_form_field.dart';

final countrySearchProvider = StateProvider.autoDispose<IsoCode?>((ref) {
  return null;
});

class SearchByCountryPage extends ConsumerWidget {
  const SearchByCountryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final service = getProductsByProvider(
      category: ProductCategory.WirelessInternationalRecharge,
    );
    final productsAsync = ref.watch(
      service,
    );
    final selectedCountry = ref.watch(countrySearchProvider);
    return Scaffold(
      appBar: AppBar(),
      body: productsAsync.when(
        error: (error, stackTrace) => ServiceErrorWidget(
          error: error.toString(),
          isRefreshing: productsAsync.isRefreshing,
          provider: service,
        ),
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        data: (products) {
          final countryCodes = products
              .map((e) => e.countryCode)
              .where((code) => code.isNotEmpty)
              .toSet();
          final isoCodes = countryCodes.map((code) {
            return IsoCode.fromJson(code);
          }).toList();

          return SearchByCountryDataFormBuilder(
            builder: (context, form, child) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Center(
                      child: CountrySelectionButton(
                        autoSelect: true,
                        value: selectedCountry,
                        countrySelectorNavigator: SearchPageDelegateNavigator(
                          favorites: [],
                          countries: isoCodes,
                        ),
                        onChanged: (value) {
                          ref.read(countrySearchProvider.notifier).state =
                              value;
                        },
                      ),
                    ),
                    if (selectedCountry != null) ...[
                      const SizedBox(height: 16),
                      Expanded(
                        child: GridProductAndGroupersView(
                          // pattern: pattern,
                          category:
                              ProductCategory.WirelessInternationalRecharge,
                          countryCode: selectedCountry.name,
                          onProductPressed: (product) {
                            product.goToFormPage(context);
                          },
                          onGrouperPressed: (grouper) {
                            InternationalByGrouperRoute(
                              grouperId: grouper.grouperId,
                            ).go(
                              context,
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class CountrySelectionButton extends StatefulWidget {
  const CountrySelectionButton({
    super.key,
    required this.value,
    required this.onChanged,
    required this.countrySelectorNavigator,
    this.autoSelect = false,
  });

  final bool autoSelect;
  final IsoCode? value;
  final Function(IsoCode? value)? onChanged;
  final CountrySelectorNavigator countrySelectorNavigator;

  @override
  State<CountrySelectionButton> createState() => _CountrySelectionButtonState();
}

class _CountrySelectionButtonState extends State<CountrySelectionButton> {
  @override
  void initState() {
    super.initState();
    if (widget.value == null && widget.autoSelect) {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        selectCountry(context);
      });
    }
  }

  @override
  void didUpdateWidget(covariant CountrySelectionButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      setState(() {});
    }
  }

  void selectCountry(BuildContext context) {
    widget.countrySelectorNavigator
        .navigate(context, FlagCache())
        .then((value) {
      if (value != null && value.isoCode != widget.value) {
        widget.onChanged?.call(value.isoCode);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final localization =
        PhoneFieldLocalization.of(context) ?? PhoneFieldLocalizationEn();
    final countryRegistry = LocalizedCountryRegistry.cached(localization);
    final country =
        widget.value == null ? null : countryRegistry.find(widget.value!);
    return OutlinedButton(
      onPressed: () {
        selectCountry(context);
      },
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: country == null
            ? Text(l10n.selectACountry, style: theme.textTheme.titleLarge)
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CountryCodeChip(
                    isoCode: country.isoCode,
                    flagSize: 32,
                    showDialCode: false,
                  ),
                  Text(country.name, style: theme.textTheme.titleLarge),
                ],
              ),
      ),
    );
  }
}
