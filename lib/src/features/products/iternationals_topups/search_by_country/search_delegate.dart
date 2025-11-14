import 'package:circle_flags/circle_flags.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:phone_form_field/phone_form_field.dart';
// ignore: implementation_imports
import 'package:phone_form_field/src/widgets/country_selector/country_selector_page.dart'
    show CountrySelectorSearchDelegate;

class SearchPageDelegateNavigator extends CountrySelectorNavigator {
  const SearchPageDelegateNavigator({
    super.countries,
    super.favorites,
    super.addSeparator,
    super.showCountryCode,
    super.sortCountries,
    super.noResultMessage,
    super.searchAutofocus = true,
    super.subtitleStyle,
    super.titleStyle,
    super.searchBoxDecoration,
    super.searchBoxTextStyle,
    super.searchBoxIconColor,
    super.scrollPhysics,
  });

  CountrySelectorSearchPageDelegate _getCountrySelectorSearchDelegate({
    required ValueChanged<Country> onCountrySelected,
    required FlagCache flagCache,
    ScrollController? scrollController,
  }) {
    return CountrySelectorSearchPageDelegate(
      onCountrySelected: onCountrySelected,
      scrollController: scrollController,
      addFavoritesSeparator: addSeparator,
      countries: countries,
      favoriteCountries: favorites ?? [],
      noResultMessage: noResultMessage,
      searchAutofocus: searchAutofocus,
      showCountryCode: showCountryCode,
      titleStyle: titleStyle,
      subtitleStyle: subtitleStyle,
      flagCache: flagCache,
    );
  }

  @override
  Future<Country?> navigate(BuildContext context, FlagCache flagCache) {
    return showSearch(
      context: context,
      delegate: _getCountrySelectorSearchDelegate(
        onCountrySelected: (country) => Navigator.pop(context, country),
        flagCache: flagCache,
      ),
    );
  }
}

class CountrySelectorSearchPageDelegate extends CountrySelectorSearchDelegate {
  CountrySelectorSearchPageDelegate({
    required super.onCountrySelected,
    required super.flagCache,
    super.scrollController,
    super.scrollPhysics,
    super.addFavoritesSeparator = true,
    super.showCountryCode = false,
    super.noResultMessage,
    super.favoriteCountries = const [],
    super.countries,
    super.searchAutofocus = true,
    super.flagSize = 40,
    super.titleStyle,
    super.subtitleStyle,
  });

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return BackButton(
      onPressed: () => context.go('/'),
    );
  }
}
