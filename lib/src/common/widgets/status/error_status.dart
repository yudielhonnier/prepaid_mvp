// import 'package:bmspay/l10n/l10n.dart';
// import 'package:bmspay/src/common/extensions/commons_extensions.dart';
// import 'package:bmspay/src/common/extensions/widget_extensions.dart';
// import 'package:bmspay/src/common/widgets/text/primary_text.dart';
// import 'package:bmspay/src/common/widgets/text/primary_title.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

class ErrorStatus extends StatelessWidget {
  const ErrorStatus({
    super.key,
    this.onPressed,
    required this.error,
  });
  final Object error;
  final void Function()? onPressed;

  @override
  Widget build(BuildContext context) {
    // final typoTheme = Theme.of(context).payTypoColors;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // PrimaryTitle(context.l10n.somethingWhenWrong),
          const Text('Something when wrong'),
          const SizedBox(
            height: 8,
          ),
          Text(
            error is DioException
                ? (error as DioException).message ??
                    // context.l10n.therewasARetryError
                    'There was a retry error'
                : error.toString(),
            textAlign: TextAlign.center,
          ),
          if (onPressed != null)
            Column(
              children: [
                const SizedBox(
                  height: 32,
                ),
                OutlinedButton(
                  onPressed: onPressed,
                  // child: PrimaryText(
                  //   context.l10n.tryAgain,
                  //   color: typoTheme.activeTextColor,
                  // ),
                  child: const Text(
                    'try again',
                    style: TextStyle(
                      color: Colors.red,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
