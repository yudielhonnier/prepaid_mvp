import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/widgets/service_error_widget.dart';
import 'package:prepaid/src/features/initialization/initialization_service.dart';

class InitializationPage extends ConsumerWidget {
  const InitializationPage({
    super.key,
    required this.child,
    this.title,
  });

  final Widget child;
  final String? title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FloatingInitializationClover(child: child);
    // final configuration = ref.watch(getConfigurationProvider);
    // switch (device) {
    //   case Device.Clover:
    //     return InitializationClover(
    //       child: child,
    //     );
    //   case Device.Web:
    //     return InitializationWeb(
    //       title: title,
    //       child: child,
    //     );
    // }
  }
}

class InitializationClover extends ConsumerWidget {
  const InitializationClover({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final initializationStatus = ref.watch(initializationServiceProvider);
    final status = initializationStatus.value;
    return Stack(
      children: [
        child,
        if (status?.inProgress ?? true)
          Positioned.fill(
            child: Builder(
              builder: (context) {
                return Scaffold(
                  backgroundColor: Colors.black.withOpacity(0.5),
                  body: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                    child: Align(
                      alignment: Alignment.bottomRight,
                      child: ProgressModal(
                        status: status,
                        isLoading: true,
                        initializationStatusAsync: initializationStatus,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class FloatingInitializationClover extends ConsumerWidget {
  const FloatingInitializationClover({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final initializationStatus = ref.watch(initializationServiceProvider);
    final status = initializationStatus.value;
    return Stack(
      children: [
        child,
        if (status?.hasError ??
            false) //false right hand because if status is null it never show error updating message
          Positioned(
            bottom: 8,
            right: 8,
            child: Transform.scale(
              scale: 0.8,
              child: ProgressModal(
                status: status,
                backgroundColor: Colors.black54,
                initializationStatusAsync: initializationStatus,
                isLoading: false,
              ),
            ),
          )
        else if (status?.inProgress ??
            true) //true right hand because if status is null it always shows updating message
          Positioned(
            bottom: 8,
            right: 8,
            child: Transform.scale(
              scale: 0.8,
              child: ProgressModal(
                status: status,
                backgroundColor: Colors.black54,
                initializationStatusAsync: initializationStatus,
                isLoading: true,
              ),
            ),
          ),
      ],
    );
  }
}

class ProgressModal extends StatelessWidget {
  const ProgressModal({
    super.key,
    required this.status,
    this.backgroundColor,
    required this.isLoading,
    required this.initializationStatusAsync,
  });

  final Color? backgroundColor;
  final InitializationState? status;
  final AsyncValue<InitializationState> initializationStatusAsync;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
            spreadRadius: 4,
          ),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: backgroundColor ?? Colors.black.withOpacity(0.2),
          borderRadius: BorderRadius.circular(16),
        ),
        width: 300,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              switch (status?.process) {
                InitializationProcessEnum.product => l10n.updatingProducts,
                InitializationProcessEnum.productGroups =>
                  l10n.updatingGroupers,
                InitializationProcessEnum.preferences =>
                  l10n.updatingPreferences,
                InitializationProcessEnum.images => l10n.updatingImages,
                InitializationProcessEnum.merchant => l10n.updatingMerchant,
                InitializationProcessEnum.auth => l10n.updatingAuthentication,
                InitializationProcessEnum.completed => l10n.done,
                InitializationProcessEnum.error => l10n.errorUpdatingData,
                _ => l10n.loading,
              },
              style: isLoading
                  ? theme.textTheme.headlineSmall!.copyWith(
                      color: Colors.white,
                    )
                  : theme.textTheme.bodyLarge!.copyWith(
                      color: Colors.white,
                    ),
            ),
            const SizedBox(
              height: 8,
            ),
            if (isLoading)
              Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: ColoredBox(
                      color: Colors.black,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: status?.processProgress,
                          child: Padding(
                            padding: const EdgeInsets.all(
                              2.0,
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(
                                16,
                              ),
                              child: LinearProgressIndicator(
                                minHeight: 4,
                                backgroundColor:
                                    theme.colorScheme.primary.withAlpha(200),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 8,
                  ),
                  Text(
                    l10n.pleaseWaitAFewSeconds,
                    style: theme.textTheme.bodySmall!.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ],
              )
            else
              ServiceErrorWidget(
                onlyRetryButton: true,
                error: '',
                isRefreshing: initializationStatusAsync.isRefreshing,
                provider: initializationServiceProvider,
              ),
          ],
        ),
      )
          .animate()
          .fadeIn()
          .animate(
            onPlay: (controller) => controller.repeat(),
          )
          .shimmer(
            delay: 1.seconds,
            duration: isLoading ? 1.seconds : 0.seconds,
          ),
    );
  }
}
