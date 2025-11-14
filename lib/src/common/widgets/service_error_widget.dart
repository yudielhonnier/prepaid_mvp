import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/l10n/l10n.dart';

class ServiceErrorWidget extends ConsumerWidget {
  const ServiceErrorWidget({
    required this.error,
    required this.isRefreshing,
    required this.provider,
    this.onlyRetryButton = false,
  });

  final String error;
  final bool isRefreshing;
  final ProviderOrFamily provider;
  final bool onlyRetryButton;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return !onlyRetryButton
        ? Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedSwitcher(
                          duration: 250.milliseconds,
                          child: isRefreshing
                              ? const SizedBox.shrink()
                              : Text(
                                  error,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                        ),
                        RetryButton(
                          isRefreshing: isRefreshing,
                          provider: provider,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          )
        : RetryButton(
            isRefreshing: isRefreshing,
            provider: provider,
          );
  }
}

class RetryButton extends ConsumerWidget {
  const RetryButton({
    super.key,
    required this.isRefreshing,
    required this.provider,
  });

  final bool isRefreshing;
  final ProviderOrFamily provider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return FilledButton.tonalIcon(
      onPressed: isRefreshing
          ? null
          : () {
              ref.invalidate(provider);
            },
      icon: isRefreshing
          ? const SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
              ),
            )
          : const Icon(Icons.refresh),
      label: Text(l10n.retry),
    );
  }
}
