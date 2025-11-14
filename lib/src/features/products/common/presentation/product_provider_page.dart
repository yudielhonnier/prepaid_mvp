// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/src/common/models/product.dart';
import 'package:prepaid/src/features/products/common/application/product_services.dart';

class ProductProviderPage extends ConsumerWidget {
  const ProductProviderPage({
    required this.code,
    required this.builder,
  });

  final String code;
  final Widget Function(BuildContext context, Product product) builder;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productAsync = ref.watch(getProductProvider(code));
    if (productAsync.value == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    } else {
      return builder(context, productAsync.value!);
    }
  }
}
