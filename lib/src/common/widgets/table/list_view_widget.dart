import 'package:flutter/material.dart';

class ListViewWidget extends StatelessWidget {
  const ListViewWidget({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
  });
  final int itemCount;
  final Widget? Function(BuildContext, int) itemBuilder;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      separatorBuilder: (context, index) => const Divider(
        height: 8,
      ),
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 0),
      itemCount: itemCount,
      itemBuilder: itemBuilder,
    );
  }
}
