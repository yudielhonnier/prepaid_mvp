import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/extensions/widget_extensions.dart';
import 'package:prepaid/src/common/utils/contants.dart';
import 'package:prepaid/src/common/widgets/status/error_status.dart';
import 'package:prepaid/src/common/widgets/status/loading_status_adaptative.dart';

Future<void> fetchPageBPBase<T>({
  required Future<BPBaseResponse<List<T>>> Function(int) fetch,
  required int pageKey,
  required PagingController<int, T> pagingController,
  required void Function(int) total,
}) async {
  try {
    final data = await fetch.call(pageKey);
    final isLastPage = data.data!.length < pageSize;
    total.call(((data.count ?? 0) / pageSize).ceil());
    if (isLastPage) {
      pagingController.appendLastPage(data.data!);
    } else {
      final nextPageKey = pageKey + 1;
      pagingController.appendPage(data.data!, nextPageKey);
    }
  } catch (error) {
    if (error is FlutterError || error is TypeError) {
      if (kDebugMode) print(error);
      return;
    }
    pagingController.error = error;
  }
}

Future<void> fetchPage<T>({
  required Future<List<T>> Function(int) fetch,
  required int pageKey,
  required PagingController<int, T> pagingController,
  required void Function(int) total,
}) async {
  try {
    final data = await fetch.call(pageKey);
    final isLastPage = data.length < pageSize;
    total.call(((data.length) / pageSize).ceil());
    if (isLastPage) {
      pagingController.appendLastPage(data);
    } else {
      final nextPageKey = pageKey + 1;
      pagingController.appendPage(data, nextPageKey);
    }
  } catch (error) {
    if (error is FlutterError || error is TypeError) {
      if (kDebugMode) print(error);
      return;
    }
    pagingController.error = error;
  }
}

PagedChildBuilderDelegate<T> pagedChildBuilderDelegate<T>({
  required BuildContext context,
  required PagingController<int, T> pagingController,
  required Widget Function(BuildContext, T, int) itemBuilder,
}) {
  final l10n = context.l10n;
  return PagedChildBuilderDelegate<T>(
    animateTransitions: true,
    newPageProgressIndicatorBuilder: (context) =>
        const LoadingStatusAdaptative().verticalPadding(10),
    noItemsFoundIndicatorBuilder: (context) => Center(
      child: Text(l10n.thereAreNoItemsToShow),
    ),
    firstPageProgressIndicatorBuilder: (context) =>
        const CircularProgressIndicator(),
    newPageErrorIndicatorBuilder: (context) => ErrorStatus(
      onPressed: pagingController.retryLastFailedRequest,
      error: l10n.anErrorOccurredPleaseTryAgain,
    ),
    firstPageErrorIndicatorBuilder: (context) => ErrorStatus(
      onPressed: pagingController.retryLastFailedRequest,
      error: l10n.anErrorOccurredPleaseTryAgain,
    ),
    itemBuilder: itemBuilder,
  );
}
