import 'package:flutter/material.dart';

class NoStatus extends StatelessWidget {
  const NoStatus({
    super.key,
    required this.title,
  });
  final String title;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(title),
    );
  }
}
