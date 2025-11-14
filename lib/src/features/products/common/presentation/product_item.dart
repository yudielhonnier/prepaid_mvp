import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:octo_image/octo_image.dart';
import 'package:prepaid/src/common/theming/constants.dart';
import 'package:prepaid/src/common/utils/contants.dart';
import 'package:prepaid/src/features/images/dependencies.dart';

class ProductGridItem extends StatelessWidget {
  const ProductGridItem({
    super.key,
    required this.name,
    this.imageName,
    this.title,
    this.onPressed,
    this.borderRadius,
    this.debugLabel,
  });

  final BorderRadius? borderRadius;
  final String? imageName;
  final String name;
  final String? debugLabel;
  final Widget? title;
  final void Function()? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: borderRadius ?? BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).colorScheme.shadow.withAlpha(40),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: AspectRatio(
                aspectRatio: kImageAspectRatio,
                child: Stack(
                  children: [
                    if (imageName != null)
                      Positioned.fill(
                        left: -5,
                        right: -5,
                        top: -5,
                        bottom: -5,
                        child: ProductImage(
                          imageName!,
                          name: name,
                        ),
                      ),
                    Positioned.fill(
                      child: MaterialButton(
                        onPressed: onPressed,
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (title != null) ...[
              const SizedBox(
                height: 8,
              ),
              Flexible(
                child: Builder(
                  builder: (context) {
                    if (title != null) {
                      return title!;
                    }

                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ],
        ),
        if (debugLabel != null && kDebugMode && DevEnvConf.showProductCode)
          Positioned(
            right: 4,
            top: 4,
            child: Container(
              color: theme.colorScheme.surface,
              padding: const EdgeInsets.all(4),
              child: Text(
                debugLabel!,
                style: theme.textTheme.bodySmall,
              ),
            ),
          ),
      ],
    );
  }
}

class ProductImage extends ConsumerWidget {
  const ProductImage(this.imageName, {super.key, required this.name});

  final String imageName;
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    final imageAsync = ref.watch(getImageProvider(imageName));
    final placeholder = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: theme.colorScheme.surface,
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            name,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
    return imageAsync.maybeWhen(
      orElse: () {
        return placeholder;
      },
      data: (image) {
        if (image.file == null || image.notAvailable) {
          return placeholder;
        }

        return OctoImage(
          fadeInDuration: 0.seconds,
          fadeOutDuration: 0.seconds,
          key: ValueKey(image.file),
          image: image.file!,
          fit: BoxFit.contain,
          imageBuilder: (context, child) {
            return child;
          },
          placeholderBuilder: (
            BuildContext context,
          ) {
            return placeholder;
          },
          errorBuilder: (context, error, stackTrace) {
            return placeholder;
          },
        );
      },
    );
  }
}
