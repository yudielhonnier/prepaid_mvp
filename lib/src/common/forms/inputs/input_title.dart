// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';

class InputTitle extends StatelessWidget {
  const InputTitle({
    super.key,
    required this.title,
    this.child,
  });

  final Widget title;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DefaultTextStyle(
          style: theme.textTheme.titleSmall!,
          child: title,
        ),
        const SizedBox(height: 4.0),
        if (child != null) child!,
      ],
    );
  }
}
