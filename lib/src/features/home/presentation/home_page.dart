// ignore_for_file: public_member_api_docs, sort_constructors_first

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/configuration/configuration.dart';
import 'package:prepaid/src/common/models/user_preferences.dart';
import 'package:prepaid/src/common/routing/routes.dart';
import 'package:prepaid/src/common/theming/constants.dart';
import 'package:prepaid/src/common/utils/package_info_service.dart';
import 'package:prepaid/src/common/utils/privacy_util.dart';
import 'package:prepaid/src/common/widgets/dialogs/markdown_dialogs.dart';
import 'package:prepaid/src/common/widgets/logo_dark_svg.dart';
import 'package:prepaid/src/common/widgets/logo_light_svg.dart';
import 'package:prepaid/src/features/administration/order/application/order_service.dart';
import 'package:prepaid/src/features/auth/presentation/controllers/auth_controller.dart';
import 'package:prepaid/src/features/images/utils.dart';
import 'package:prepaid/src/features/products/common/application/product_services.dart';
import 'package:prepaid/src/features/products/common/presentation/product_item.dart';
import 'package:prepaid/src/features/products/common/utils/product_universal_action.dart';
import 'package:prepaid/src/features/registration/presentation/registration_selection_page.dart';
import 'package:prepaid/src/features/settings/services/preferences_provider.dart';
import 'package:prepaid/src/features/support/support_dialog.dart';
import 'package:responsive_builder/responsive_builder.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final configuration = ref.watch(getConfigurationProvider);
    return configuration.pages.homePage ?? const SizedBox.shrink();
  }
}

class TopProductsSection extends StatelessWidget {
  const TopProductsSection({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Consumer(
      builder: (context, ref, child) {
        final products = ref.watch(getTopSellingProductProvider).value ?? [];
        if (products.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 32.0,
              ),
              child: Text(
                l10n.topProducts,
                style: theme.textTheme.displaySmall,
              ),
            ),
            const SizedBox(
              height: 4,
            ),
            Expanded(
              child: ResponsiveBuilder(
                builder: (context, sizing) {
                  if (sizing.isTablet || sizing.isDesktop) {
                    return LayoutBuilder(
                      builder: (contex, constraints) {
                        return ListView(
                          itemExtent: constraints.maxHeight,
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          scrollDirection: Axis.horizontal,
                          children: products
                              .map(
                                (e) => Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: ProductGridItem(
                                    name: e.name,
                                    debugLabel: e.code,
                                    imageName: ImageUtils.getProductImageName(
                                      e.code,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                    onPressed: () {
                                      e.goToFormPage(context);
                                    },
                                  ),
                                ),
                              )
                              .toList(),
                        );
                      },
                    );
                  } else {
                    return GridView(
                      shrinkWrap: true,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        childAspectRatio: kImageAspectRatio * 0.9,
                      ),
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 64),
                      children: products
                          .map(
                            (e) => Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: ProductGridItem(
                                name: e.name,
                                debugLabel: e.code,
                                imageName: ImageUtils.getProductImageName(
                                  e.code,
                                ),
                                borderRadius: BorderRadius.circular(8),
                                onPressed: () {
                                  e.goToFormPage(context);
                                },
                              ),
                            ),
                          )
                          .toList(),
                    );
                  }
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class HomeDrawer extends ConsumerWidget {
  const HomeDrawer({
    super.key,
    required this.isExpanded,
  });

  final bool isExpanded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final auth = ref.watch(authControllerProvider).asData?.value;
    final configuration = ref.watch(getConfigurationProvider);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isExpanded)
                  Expanded(
                    child: Padding(
                      padding:
                          const EdgeInsets.only(left: 4.0, top: 12, bottom: 16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Image.asset(
                          //   'assets/images/b-prepayd_gray-burgundy-logo.svg',
                          //   width: 60,
                          //   height: 60,
                          // ),
                          Expanded(
                            child: Consumer(
                              builder: (context, ref, child) {
                                final infoAsync =
                                    ref.watch(getPackageInfoProvider);
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      height: 40,
                                      width: 160,
                                      child: isDarkMode
                                          ? const LogoDarkSvg()
                                          : const LogoLightSvg(),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(left: 15),
                                      child: Text(
                                        'v${infoAsync.value?.version ?? '...'}',
                                        style: theme.textTheme.bodySmall,
                                        maxLines: 1,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Consumer(
                    builder: (context, ref, child) {
                      final preferencesAsync =
                          ref.watch(preferencesControllerProvider);

                      return preferencesAsync.maybeWhen(
                        orElse: () => const SizedBox.shrink(),
                        data: (preferences) {
                          return IconButton(
                            icon: Icon(
                              switch (ThemeMode.values[preferences.themeMode]) {
                                ThemeMode.dark => Icons.light_mode,
                                ThemeMode.light => Icons.dark_mode,
                                ThemeMode.system => Icons.brightness_auto,
                              },
                            ),
                            onPressed: () {
                              ref
                                  .read(preferencesControllerProvider.notifier)
                                  .setMode(
                                    preferences.themeMode ==
                                            ThemeMode.dark.index
                                        ? ThemeMode.light
                                        : ThemeMode.dark,
                                  );
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
            if (configuration.device.dontNeedHomePageAuthentication ||
                (auth != null && !auth.isUnauthenticated))
              ListTileDrawer(
                isExpanded: isExpanded,
                icon: Icons.admin_panel_settings,
                title: l10n.administration,
                onTap: () {
                  const AdministrationRoute().go(context);
                },
              )
            else
              ListTileDrawer(
                isExpanded: isExpanded,
                icon: Icons.person_add,
                title: l10n.registerNow,
                subtitle:
                    l10n.youAreCurrentlyUsingADemoAccountRegisterToStartSelling,
                onTap: () {
                  showRegistrationMethodSelection(context);
                },
              ),
            Stack(
              children: [
                ListTileDrawer(
                  isExpanded: isExpanded,
                  icon: Icons.pending_actions_outlined,
                  title: l10n.pendingOrders,
                  onTap: () {
                    const PendingOrdersRoute().go(context);
                  },
                ),
                Consumer(
                  builder: (context, ref, child) {
                    final pendingOrderAsync =
                        ref.watch(getAllOrdersPendingProvider());

                    return pendingOrderAsync.maybeWhen(
                      orElse: () => const SizedBox.shrink(),
                      data: (orders) {
                        return orders.isNotEmpty
                            ? Padding(
                                padding: const EdgeInsets.all(4.0),
                                child: Badge.count(
                                  count: orders.length,
                                  backgroundColor: Colors.blueAccent,
                                ),
                              )
                            : const SizedBox.shrink();
                      },
                    );
                  },
                ),
              ],
            ),
            ListTileDrawer(
              isExpanded: isExpanded,
              icon: Icons.settings,
              title: l10n.settings,
              onTap: () {
                const SettingsRoute().go(context);
              },
            ),
            ListTileDrawer(
              isExpanded: isExpanded,
              icon: Icons.support_agent,
              title: l10n.contactSupport,
              subtitleTextStyle: theme.textTheme.bodySmall,
              onTap: () {
                showSupportDialog(context);
              },
            ),
            if (isExpanded)
              if (configuration.device.dontNeedHomePageAuthentication ||
                  (auth != null && !auth.isUnauthenticated)) ...[
                const Divider(),
                ListTileDrawer(
                  onTap: () {
                    ref.read(authControllerProvider.notifier).logout();
                    const LoginRoute().go(context);
                  },
                  isExpanded: isExpanded,
                  icon: Icons.logout,
                  title: l10n.logout,
                ),
              ],
            const Spacer(),
            if (isExpanded)
              Center(
                child: Text.rich(
                  TextSpan(
                    children: <TextSpan>[
                      TextSpan(
                        text: l10n.termOfUse,
                        style: const TextStyle(
                          decoration: TextDecoration.underline,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () async {
                            await showMarkDownDialog(
                              context,
                              data: termsofUseRaw,
                            );
                          },
                      ),
                      // can add more TextSpans here...
                    ],
                  ),
                ),
              ),
            const SizedBox(
              height: 16,
            ),
            if (isExpanded)
              Center(
                child: Text.rich(
                  TextSpan(
                    children: <TextSpan>[
                      TextSpan(
                        text: l10n.privacyPolicy,
                        style: const TextStyle(
                          decoration: TextDecoration.underline,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () async {
                            await showMarkDownDialog(
                              context,
                              data: privacyRaw,
                            );
                          },
                      ),
                      // can add more TextSpans here...
                    ],
                  ),
                ),
              ),
            Consumer(
              builder: (context, ref, child) {
                final preferencesAsync =
                    ref.watch(preferencesControllerProvider);

                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 20),
                  width: 200,
                  child: preferencesAsync.when(
                    error: (error, stackTrace) => Center(
                      child: Text(error.toString()),
                    ),
                    loading: () => const Center(
                      child: CircularProgressIndicator(),
                    ),
                    data: (preferences) {
                      return DropdownButtonFormField(
                        value: preferences.locale.languageCode,
                        style: Theme.of(context).textTheme.bodySmall,
                        iconSize: 12,
                        isExpanded: true,
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.all(8),
                          labelStyle: Theme.of(context).textTheme.bodySmall,
                        ),
                        onChanged: (value) {
                          if (value != null) {
                            ref
                                .read(
                                  preferencesControllerProvider.notifier,
                                )
                                .setLanguage(value);
                          }
                        },
                        items: [
                          DropdownMenuItem(
                            value: 'en',
                            child: Text(
                              isExpanded ? 'English' : 'EN',
                              maxLines: 1,
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'es',
                            child: Text(
                              isExpanded ? 'Español' : 'ES',
                              maxLines: 1,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class ListTileDrawer extends StatelessWidget {
  const ListTileDrawer({
    super.key,
    required this.icon,
    required this.onTap,
    required this.title,
    required this.isExpanded,
    this.subtitle,
    this.subtitleTextStyle,
  });

  final IconData icon;
  final void Function() onTap;
  final String title;
  final String? subtitle;
  final TextStyle? subtitleTextStyle;
  final bool isExpanded;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        // Container for styling and padding
        height: 40, // Adjust padding as needed
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min, // Adjust width as needed
            children: [
              Icon(icon),
              if (isExpanded) ...[
                const SizedBox(
                  width: 8,
                ), // Adjust spacing between icon and text
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium, // Adjust style if needed
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
