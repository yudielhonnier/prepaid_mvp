import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:prepaid/src/common/utils/contants.dart';
import 'package:prepaid/src/common/utils/paged_view_utils.dart';

class PagedListViewWidget<T> extends ConsumerStatefulWidget {
  const PagedListViewWidget({
    super.key,
    this.firstElements,
    required this.fetch,
    required this.itemBuilder,
    this.invisibleItemsThreshold = 2,
  });

  final Future<List<T>> Function(int) fetch;
  final List<T>? firstElements;
  final Widget Function(BuildContext context, T element, int total, int index)
      itemBuilder;
  final int invisibleItemsThreshold;

  @override
  ConsumerState<PagedListViewWidget<T>> createState() =>
      _PagedListViewWidgetState<T>();
}

class _PagedListViewWidgetState<T>
    extends ConsumerState<PagedListViewWidget<T>> {
  late PagingController<int, T> _pagingController;
  int total = 0;

  @override
  void dispose() {
    _pagingController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    _pagingController = PagingController(
      firstPageKey: 1,
      invisibleItemsThreshold: widget.invisibleItemsThreshold,
    );

    final first = widget.firstElements;
    //todo: verify when has next
    final bool hasNext = first!.length == pageSize;
    if (hasNext) {
      _pagingController.appendPage(
        first,
        2,
      );
    } else {
      _pagingController.appendLastPage(first);
    }

    _pagingController.addPageRequestListener(
      (pageKey) => fetchPage(
        fetch: widget.fetch,
        pageKey: pageKey,
        pagingController: _pagingController,
        total: (p0) => total = p0,
      ),
    );
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification is ScrollUpdateNotification) {
          if (notification.metrics.axis == Axis.vertical) {
            FocusManager.instance.primaryFocus?.unfocus();
          }
        }
        return false;
      },
      child: PagedListView<int, T>.separated(
        separatorBuilder: (context, index) => const Divider(height: 8),
        pagingController: _pagingController,
        addAutomaticKeepAlives: false,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        builderDelegate: pagedChildBuilderDelegate(
          context: context,
          itemBuilder: (p0, p1, p2) =>
              widget.itemBuilder.call(p0, p1, total, p2),
          pagingController: _pagingController,
        ),
      ),
    );
  }
}
