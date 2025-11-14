import 'package:flutter/material.dart';
import 'package:prepaid/src/common/extensions/widget_extensions.dart';

class DefaultTabBarWidget extends StatelessWidget {
  const DefaultTabBarWidget({
    super.key,
    required this.length,
    this.initialIndex = 0,
    required this.tabs,
    required this.views,
    this.onTap,
    this.isScrollable = false,
  });
  final int length;
  final int initialIndex;
  final List<String> tabs;
  final List<Widget> views;
  final void Function(int)? onTap;
  final bool isScrollable;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: length,
      initialIndex: initialIndex,
      child: Column(
        children: [
          TabBar(
            isScrollable: isScrollable,
            onTap: onTap,
            indicatorSize: TabBarIndicatorSize.tab,
            indicator: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
              border: Border(
                bottom: BorderSide(
                  color: Theme.of(context).colorScheme.primary,
                  width: 3,
                ),
              ),
            ),
            dividerColor: Colors.transparent,
            tabs: tabs
                .map(
                  (e) => Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [Text(e).horizontalPadding(16)],
                    ),
                  ),
                )
                .toList(),
          ),
          Expanded(
            child: TabBarView(
              children: views,
            ),
          ),
        ],
      ),
    );
  }
}
