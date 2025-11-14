import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AlphabetScrollView extends StatefulWidget {
  const AlphabetScrollView({
    super.key,
    required this.indexes,
    required this.itemCount,
    required this.itemExtend,
    required this.builder,
    this.indexStyle,
  });

  final List<String> indexes;
  final int itemCount;
  final double itemExtend;
  final Widget Function(BuildContext context, int index) builder;
  final TextStyle? indexStyle;

  @override
  State<AlphabetScrollView> createState() => _AlphabetScrollViewState();
}

class _AlphabetScrollViewState extends State<AlphabetScrollView> {
  late List<String> _chars;
  late Map<String, List<String>> _valuesByIndex;
  final Map<String, GlobalKey> _keys = {};

  @override
  void initState() {
    super.initState();

    _chars = widget.indexes.map((e) => e[0]).toSet().toList();
    // fill keys
    for (final char in _chars) {
      _keys[char] = GlobalKey();
    }

    _valuesByIndex = {
      for (final char in _chars)
        char: widget.indexes.where((value) => value[0] == char).toList(),
    };
  }

  void _scollToPosition(String char) {
    WidgetsBinding.instance.addPostFrameCallback(
      (_) {
        final key = _keys[char]!;
        if (key.currentContext != null) {
          Scrollable.ensureVisible(
            key.currentContext!,
            alignment: 0.5,
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    int currentIndex = 0;

    return Row(
      children: [
        // build alphabetic scrollable list
        const SizedBox(
          width: 4,
        ),
        SizedBox(
          width: 60,
          child: StatefulBuilder(
            builder: (context, setState) {
              return AlphabetIndex(
                chars: _chars,
                currentIndex: currentIndex,
                onChange: (index) {
                  if (index != currentIndex) {
                    _scollToPosition(_chars[index]);
                    setState(() {
                      currentIndex = index;
                    });
                  }
                },
              );
            },
          ),
        ),
        const SizedBox(
          width: 4,
        ),
        Expanded(
          child: CustomScrollView(
            slivers: [
              for (final char in _chars) ...[
                SliverToBoxAdapter(
                  key: _keys[char],
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(16),
                      ),
                      color: Theme.of(context)
                          .colorScheme
                          .surfaceVariant
                          .withOpacity(0.5),
                    ),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: Text(char),
                  ),
                ),
                SliverList(
                  // itemExtent: widget.itemExtend,
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final realIndex =
                          widget.indexes.indexOf(_valuesByIndex[char]![index]);

                      return widget.builder(context, realIndex);
                    },
                    childCount: _valuesByIndex[char]!.length,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class AlphabetIndex extends StatelessWidget {
  const AlphabetIndex({
    super.key,
    required this.currentIndex,
    required this.chars,
    required this.onChange,
    this.indexStyle,
  });

  final int currentIndex;
  final List<String> chars;
  final void Function(int index) onChange;
  final TextStyle? indexStyle;

  void _onChange(double y, double itemSize) {
    if (y >= 0 && y < (itemSize * chars.length)) {
      final index = y ~/ itemSize;
      if (currentIndex != index) {
        HapticFeedback.lightImpact();
        onChange(index);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = indexStyle ?? theme.textTheme.labelLarge!;
    final size = style.fontSize! + 10;
    return GestureDetector(
      onVerticalDragDown: (details) {
        _onChange(details.localPosition.dy, size);
      },
      onVerticalDragUpdate: (details) {
        _onChange(details.localPosition.dy, size);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < chars.length; i++)
            Flexible(
              child: Container(
                height: size,
                width: 60,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: i == currentIndex
                      ? theme.colorScheme.surfaceVariant.withOpacity(0.5)
                      : theme.colorScheme.background,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Text(
                    chars[i],
                    textAlign: TextAlign.center,
                    style: style.copyWith(
                      color:
                          i == currentIndex ? theme.colorScheme.primary : null,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
