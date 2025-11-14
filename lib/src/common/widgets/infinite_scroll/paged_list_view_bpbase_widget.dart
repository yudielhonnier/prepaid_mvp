import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:prepaid/src/common/utils/paged_view_utils.dart';

class PagedListViewBPBaseWidget<T> extends ConsumerStatefulWidget {
  const PagedListViewBPBaseWidget({
    super.key,
    this.firstElements,
    required this.fetch,
    required this.itemBuilder,
    this.invisibleItemsThreshold = 2,
  });

  final Future<BPBaseResponse<List<T>>> Function(int) fetch;
  final BPBaseResponse<List<T>>? firstElements;
  final Widget Function(BuildContext context, T element, int total, int index)
      itemBuilder;
  final int invisibleItemsThreshold;

  @override
  ConsumerState<PagedListViewBPBaseWidget<T>> createState() =>
      _PagedListViewBPBaseWidgetState<T>();
}

class _PagedListViewBPBaseWidgetState<T>
    extends ConsumerState<PagedListViewBPBaseWidget<T>> {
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

    if (first!.data != null) {
      final bool hasNext = first.data!.length < first.count!;

      if (hasNext) {
        _pagingController.appendPage(
          first.data!,
          2,
        );
      } else {
        _pagingController.appendLastPage(first.data!);
      }
    }

    _pagingController.addPageRequestListener(
      (pageKey) => fetchPageBPBase(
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
