import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:prepaid/src/common/extensions/widget_extensions.dart';

class ElementWidget extends HookWidget {
  const ElementWidget({
    super.key,
    required this.title,
    this.subtitleWidget1,
    this.subtitleWidget2,
    this.subtitleWidget3,
    this.subtitle1,
    this.subtitle2,
    this.subtitle3,
    this.enableSelect = false,
    this.defaultValueSelect = false,
    this.onChangedSelect,
    this.details,
    this.prefixWidget,
    this.suffixWidget = const Icon(Icons.keyboard_arrow_right),
    this.avatar,
    this.index,
    this.colorTitle,
    this.detailsIconSize = 33,
    this.onTap,
  })  : assert(
          subtitleWidget1 == null || subtitle1 == null,
        ),
        assert(
          subtitleWidget2 == null || subtitle2 == null,
        ),
        assert(
          subtitleWidget3 == null || subtitle3 == null,
        );
  final String? title;
  final Widget? subtitleWidget1;
  final Widget? subtitleWidget2;
  final Widget? subtitleWidget3;
  final String? subtitle1;
  final String? subtitle2;
  final String? subtitle3;
  final bool enableSelect;
  final bool defaultValueSelect;
  final void Function(bool?)? onChangedSelect;
  final void Function()? details;
  final Widget? prefixWidget;
  final Widget? suffixWidget;
  final Widget? avatar;
  final int? index;
  final Color? colorTitle;
  final double detailsIconSize;
  final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    // final theme = Theme.of(context);
    final valueSelect = useState(defaultValueSelect);
    const fontSize = 17.0;
    final theme = Theme.of(context);
    // final backgroundColor = Colors.transparent;
    return InkWell(
      onTap: onTap ?? details,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 2,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (enableSelect)
              Checkbox(
                value: valueSelect.value,
                onChanged: (value) {
                  valueSelect.value = value!;
                  onChangedSelect?.call(value);
                },
              ),
            if (prefixWidget != null) prefixWidget!.horizontalPadding(8),
            if (avatar != null)
              CircleAvatar(radius: 30, child: avatar).horizontalPadding(8),
            Expanded(
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title ?? '-',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: fontSize,
                                color: colorTitle,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            if (subtitleWidget1 != null)
                              subtitleWidget1!.verticalPadding(2)
                            else if (subtitle1 != null)
                              Text(
                                subtitle1!,
                                maxLines: 1,
                                style: TextStyle(
                                  color: theme.textTheme.bodyLarge?.color,
                                  fontSize: fontSize,
                                ),
                              ),
                            if (subtitleWidget3 != null)
                              subtitleWidget3!.verticalPadding(2)
                            else if (subtitle3 != null)
                              Text(
                                subtitle3!,
                                maxLines: 1,
                                style: TextStyle(
                                  color: theme.textTheme.bodyLarge?.color,
                                  fontSize: fontSize,
                                ),
                              ),
                            if (subtitleWidget2 != null)
                              subtitleWidget2!.verticalPadding(2)
                            else if (subtitle2 != null)
                              Text(
                                subtitle2!,
                                maxLines: 2,
                                textAlign: TextAlign.start,
                                style: TextStyle(
                                  color: theme.textTheme.bodyLarge?.color
                                      ?.withOpacity(0.75),
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (suffixWidget != null) suffixWidget!,
                    ],
                  ),
                  // Divider(
                  //   color: theme.textTheme.bodyLarge?.color,
                  // ),
                ],
              ),
            ),
          ],
        ).horizontalPadding(8),
      ),
    );
  }
}
