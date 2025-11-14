import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/src/common/widgets/service_error_widget.dart';
import 'package:prepaid/src/common/widgets/status/data_status.dart';
import 'package:prepaid/src/common/widgets/status/loading_status_adaptative.dart';

class ProviderStatus<T> extends ConsumerWidget {
  const ProviderStatus({
    super.key,
    required this.provider,
    required this.data,
    this.object,
    this.noItems,
    this.header,
  });
  final AutoDisposeFutureProvider<T> provider;
  final Widget Function(T) data;
  final List? Function(T)? object;
  final Widget? noItems;
  final Widget Function(T?)? header;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(provider);
    return RefreshIndicator.adaptive(
      onRefresh: () => ref.refresh(provider.future),
      child: value.when(
        skipLoadingOnReload: false,
        skipLoadingOnRefresh: false,
        data: (data) => Column(
          children: [
            if (header != null) header!.call(data),
            Expanded(
              child: DataStatus(
                object: object?.call(data) ?? data,
                noItems: noItems,
                child: this.data.call(data),
              ),
            ),
          ],
        ),
        error: (error, _) => ServiceErrorWidget(
          error: error.toString(),
          isRefreshing: value.isRefreshing,
          provider: provider,
        ),
        loading: () => Column(
          children: [
            if (header != null) header!.call(null),
            const Expanded(child: LoadingStatusAdaptative()),
          ],
        ),
      ),
    );
  }
}
