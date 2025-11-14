// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/src/common/widgets/search_input.dart';
import 'package:prepaid/src/features/products/common/presentation/grid_layout_views.dart';
import 'package:prepaid/src/features/products/common/utils/product_universal_action.dart';

final searchProvider = StateProvider.autoDispose<String>((ref) {
  return '';
});

class SearchPage extends ConsumerWidget {
  const SearchPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pattern = ref.watch(searchProvider);
    return Scaffold(
      appBar: AppBar(
        title: SearchTextInput(
          isLoading: false,
          autofocus: true,
          onChanged: (value) {
            ref.read(searchProvider.notifier).state = value;
          },
        ),
      ),
      body: GridProductsView(
        pattern: pattern,
        onProductPressed: (product) {
          product.goToFormPage(context);
        },
      ),
    );
  }
}
