import 'package:flutter/material.dart';

class RowWidget extends StatelessWidget {
  const RowWidget({
    super.key,
    required this.title,
    required this.value,
    this.subtitle,
    this.prefixValue = '',
    this.icon,
    this.fontSize = 17,
    this.color,
    this.boldSubtitle = false,
  });

  final IconData? icon;
  final String title;
  final Widget? subtitle;
  final String? prefixValue;
  final String? value;
  final double fontSize;
  final Color? color;
  final bool boldSubtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return value != null && value!.isNotEmpty
        ? ListTile(
            titleTextStyle: theme.textTheme.titleSmall,
            subtitleTextStyle: theme.textTheme.bodyLarge,
            title: Row(
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: 16,
                  ),
                  const SizedBox(
                    width: 4,
                  ),
                ],
                Text(title),
              ],
            ),
            subtitle: subtitle ??
                Text(
                  '$prefixValue ${value ?? '-'}'.trim(),
                ),
          )
        : Container();
  }
}
