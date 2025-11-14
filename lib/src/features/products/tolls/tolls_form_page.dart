import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:flutter/material.dart';
import 'package:prepaid/src/common/models/product.dart';
import 'package:prepaid/src/features/products/tolls/tolls_documents_form_view.dart';
import 'package:prepaid/src/features/products/tolls/tolls_transponder_form_view.dart';

/// This are custom denominations for tolls
const tollDenominations = [10, 15, 20, 25, 30, 35, 40, 50, 60, 70, 80, 100];

class TollFormPage extends StatelessWidget {
  const TollFormPage({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    if (product.typeId == ProductType.TollDocumentPayment) {
      return TollsDocumentPaymentFormPage(product: product);
    } else {
      return TollAccountReloadFormPage(product: product);
    }
  }
}

void showGallery(BuildContext context, {required List<ImageProvider> images}) {
  showDialog(
    barrierDismissible: true,
    context: context,
    builder: (context) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton.filledTonal(
            onPressed: () {
              Navigator.of(context).pop();
            },
            icon: const Icon(
              Icons.close,
            ),
          ),
          backgroundColor: Colors.transparent,
        ),
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        body: PageView(
          controller: PageController(
            viewportFraction: 0.7,
          ),
          scrollDirection: Axis.vertical,
          children: images
              .map(
                (image) => Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Image(
                    image: image,
                    fit: BoxFit.contain,
                  ),
                ),
              )
              .toList(),
        ),
      );
    },
  );
}
