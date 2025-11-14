import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/configuration/configuration.dart';
import 'package:prepaid/src/common/toast/toast_app.dart';
import 'package:prepaid/src/features/administration/serial_number/serial_number_service.dart';
import 'package:prepaid/src/features/auth/presentation/controllers/auth_controller.dart';
import 'package:url_launcher/url_launcher.dart';

void showSupportDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => const SupportDialogWidget(),
  );
}

class SupportDialogWidget extends StatelessWidget {
  const SupportDialogWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        final l10n = context.l10n;
        final serialNumber = ref.watch(serialNumberProvider);
        final auth = ref.watch(authControllerProvider).asData?.value;
        final configuration = ref.watch(getConfigurationProvider);
        return Center(
          child: AlertDialog(
            title: Text(l10n.contactSupport),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ListTile(
                  leading: Icon(Icons.phone),
                  title: Text(kSupportPhone),
                ),
                ListTile(
                  leading: const Icon(Icons.email),
                  title: const Text(kSupportEmail),
                  onTap: () async {
                    if (configuration.device.sendEmailSupportDialog) {
                      final emailUri = Uri(
                        scheme: 'mailto',
                        path: kSupportEmail,
                      );

                      if (await canLaunchUrl(emailUri)) {
                        await launchUrl(emailUri);
                      } else {
                        if (!context.mounted) return;
                        ToastPrepaid.showFailed(
                          context,
                          message: l10n.sendingEmailError(kSupportEmail),
                        );
                      }
                    }
                  },
                ),
                if (configuration.device.hasSerialNumber)
                  ListTile(
                    title: Text(l10n.serialNumber),
                    subtitle: Text(serialNumber.asData?.value ?? ''),
                  ),
                if (auth != null && !auth.isUnauthenticated)
                  ListTile(
                    title: Text(l10n.merchantId),
                    subtitle: Text(auth.merchantId.toString()),
                  ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          ),
        );
      },
    );
  }
}

const String kSupportPhone = '+1 (305) 718-2570';
const String kSupportEmail = 'support@blackstoneonline.com';
