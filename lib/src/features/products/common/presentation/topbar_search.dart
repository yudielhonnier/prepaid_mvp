import 'package:flutter/material.dart';
import 'package:responsive_builder/responsive_builder.dart';

({PreferredSizeWidget? onMobile, Widget? onDesktop}) searchBuilder(
  BuildContext context, {
  required Widget child,
}) {
  return getValueForScreenType(
    context: context,
    mobile: (
      onMobile: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: child,
      ),
      onDesktop: null,
    ),
    tablet: (
      onMobile: null,
      onDesktop: child,
    ),
  );
}
