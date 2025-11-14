import 'package:flutter/material.dart';
import 'package:responsive_builder/responsive_builder.dart';

class ResponsiveFlexBuilder extends StatelessWidget {
  const ResponsiveFlexBuilder({
    super.key,
    required this.children,
    required this.horizontalBuilder,
    required this.verticalBuilder,
  });

  final List<Widget> children;
  final List<Widget> Function(BuildContext context, List<Widget> children)
      horizontalBuilder;
  final List<Widget> Function(BuildContext context, List<Widget> children)
      verticalBuilder;

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInformation) {
        if (sizingInformation.isMobile) {
          return SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: verticalBuilder(context, children),
            ),
          );
        } else {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: horizontalBuilder(context, children),
          );
        }
      },
    );
  }
}
