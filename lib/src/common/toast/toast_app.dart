import 'package:animated_toast_list/animated_toast_list.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/theming/theme.dart';
import 'package:url_launcher/url_launcher.dart';

enum ToastType { success, failed, warning, info }

class ToastPrepaid {
  ToastPrepaid._();

  static void showSuccess(
    BuildContext context, {
    required String message,
    String? title,
    String? link,
  }) {
    _showToast(context, message, ToastType.success, title: title, link: link);
  }

  static void showFailed(
    BuildContext context, {
    required String message,
    String? title,
    String? link,
  }) {
    _showToast(context, message, ToastType.failed, title: title, link: link);
  }

  static void showWarning(
    BuildContext context, {
    required String message,
    String? title,
    String? link,
  }) {
    _showToast(context, message, ToastType.warning, title: title, link: link);
  }

  static void showInfo(
    BuildContext context, {
    required String message,
    String? title,
    String? link,
  }) {
    _showToast(context, message, ToastType.info, title: title, link: link);
  }

  static void _showToast(
    BuildContext context,
    String message,
    ToastType type, {
    String? title,
    String? link,
  }) {
    context.showToast<ToastPrepaidModel>(
      ToastPrepaidModel(message: message, type: type, title: title, link: link),
    );
  }

  static Widget buildToast(
    BuildContext context,
    ToastPrepaidModel item,
    int index,
    Animation<double> animation,
  ) {
    return ToastPrepaidItem(
      animation: animation,
      item: item,
      onTap: () => context.hideToast(
        item,
        (context, animation) => buildToast(context, item, index, animation),
      ),
    );
  }
}

class ToastPrepaidModel {
  ToastPrepaidModel({
    required this.message,
    required this.type,
    this.title,
    this.link,
  });

  final String message;
  final String? title;
  final String? link;
  final ToastType type;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ToastPrepaidModel &&
        other.message == message &&
        other.title == title &&
        other.link == link &&
        other.type == type;
  }

  @override
  int get hashCode {
    return message.hashCode ^ title.hashCode ^ link.hashCode ^ type.hashCode;
  }

  @override
  String toString() {
    return 'ToastPrepaidModel(message: $message, title: $title, link: $link, type: $type)';
  }
}

class ToastPrepaidItem extends StatelessWidget {
  const ToastPrepaidItem({
    super.key,
    this.onTap,
    required this.animation,
    required this.item,
  });

  final Animation<double> animation;
  final VoidCallback? onTap;
  final ToastPrepaidModel item;

  String? get link => item.link;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    var foregroundColor = theme.toastStyle.successColor;

    switch (item.type) {
      case ToastType.success:
        foregroundColor = theme.toastStyle.successColor;
      case ToastType.failed:
        foregroundColor = theme.toastStyle.errorColor;
      case ToastType.warning:
        foregroundColor = theme.toastStyle.warningColor;
      case ToastType.info:
        foregroundColor = theme.toastStyle.blueAccentColor;
    }

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(16.0)),
        child: FadeTransition(
          opacity: animation,
          child: SizeTransition(
            sizeFactor: animation,
            child: LayoutBuilder(
              builder: (context, constrains) {
                return Card(
                  // color: theme.toastStyle.blueAccentColorVariant,
                  elevation: 8,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(16.0)),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        left: 2,
                        top: 0,
                        bottom: 0,
                        child: _getBannerType(context, item.type),
                      ),
                      Positioned(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  _getIconFromType(context, item.type),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        if (item.title != null) ...[
                                          Text(
                                            item.title!,
                                            style: theme.textTheme.titleLarge!
                                                .copyWith(
                                              color: foregroundColor,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                        ],
                                        Text(
                                          item.message,
                                          style: theme.textTheme.bodyLarge!
                                              .copyWith(
                                            color: foregroundColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Align(
                                    alignment: Alignment.topRight,
                                    child: IconButton(
                                      icon: const Icon(
                                        Icons.close,
                                        size: 16,
                                      ),
                                      onPressed: () => onTap?.call(),
                                    ),
                                  ),
                                ],
                              ),
                              if (link != null) ...[
                                const SizedBox(height: 6),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: () =>
                                        openLink(context, link: link!),
                                    child: Text(
                                      context.l10n.open,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            color:
                                                theme.toastStyle.grayTextColor,
                                          ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _getBannerType(BuildContext context, ToastType type) {
    final toastStyle = Theme.of(context).toastStyle;
    switch (type) {
      case ToastType.success:
        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                bottomLeft: Radius.circular(16),
              ),
              child: Container(width: 8, color: toastStyle.successColor),
            ),
          ],
        );
      case ToastType.warning:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                bottomLeft: Radius.circular(16),
              ),
              child: Container(width: 8, color: toastStyle.warningColor),
            ),
          ],
        );
      case ToastType.info:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                bottomLeft: Radius.circular(16),
              ),
              child: Container(width: 8, color: toastStyle.blueAccentColor),
            ),
          ],
        );
      case ToastType.failed:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                bottomLeft: Radius.circular(16),
              ),
              child: Container(width: 8, color: toastStyle.errorColor),
            ),
          ],
        );
      default:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                bottomLeft: Radius.circular(16),
              ),
              child: Container(width: 8, color: toastStyle.successColor),
            ),
          ],
        );
    }
  }

  Widget _getIconFromType(BuildContext context, ToastType type) {
    final toastStyle = Theme.of(context).toastStyle;
    switch (type) {
      case ToastType.success:
        return Icon(
          Icons.check_circle_outline_outlined,
          color: toastStyle.successColor,
        );
      case ToastType.warning:
        return Icon(
          Icons.error_outline_rounded,
          color: toastStyle.warningColor,
          size: 32,
        );
      case ToastType.info:
        return Icon(
          Icons.info_outline_rounded,
          color: toastStyle.blueAccentColor,
          size: 32,
        );
      case ToastType.failed:
        return Icon(
          Icons.error_outline,
          color: toastStyle.errorColor,
          size: 32,
        );
      default:
        return Icon(
          Icons.check_circle_outline_outlined,
          color: toastStyle.successColor,
          size: 32,
        );
    }
  }

  void openLink(BuildContext context, {required String link}) {
    final uriLink = Uri.tryParse(link);
    final isInvalidLink = uriLink == null;
    final isExternalLink =
        uriLink?.scheme == 'https' || uriLink?.scheme == 'http';

    if (isInvalidLink) return;

    if (isExternalLink) {
      launchUrl(Uri.parse(link));
    } else {
      context.go(link);
    }
  }
}
