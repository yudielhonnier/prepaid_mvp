import 'package:flutter/material.dart';

class PopupWidget<T> extends StatelessWidget {
  const PopupWidget({
    required this.items,
    required this.icon,
    this.onSelected,
    super.key,
    this.radius,
    this.color,
    this.enabled = true,
  });
  final double? radius;
  final Color? color;
  final Widget icon;
  final List<PopupMenuEntry<T>> items;
  final void Function(T)? onSelected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<T>(
      enabled: enabled,
      icon: icon,
      color: color,
      itemBuilder: (_) => items,
      onSelected: onSelected,
    );
  }
}
