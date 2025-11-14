import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:prepaid/l10n/l10n.dart';

class SearchTextInput extends StatefulWidget {
  const SearchTextInput({
    super.key,
    required this.isLoading,
    this.onSumitted,
    this.onChanged,
    this.autofocus = false,
  });

  final bool isLoading;
  final bool autofocus;
  final void Function(String pattern)? onSumitted;
  final void Function(String pattern)? onChanged;

  @override
  State<SearchTextInput> createState() => _SearchTextInputState();
}

class _SearchTextInputState extends State<SearchTextInput> {
  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Stack(
            alignment: Alignment.center,
            children: [
              TextFormField(
                controller: _controller,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: l10n.search,
                  prefixIcon: widget.isLoading
                      ? const SizedBox.shrink(
                          child: Center(
                            child: SizedBox.square(
                              dimension: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            ),
                          ),
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(100),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(100),
                    borderSide: BorderSide(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
                onChanged: (value) {
                  widget.onChanged?.call(value);
                  setState(() {});
                },
                autofocus: widget.autofocus,
                onFieldSubmitted: widget.onSumitted,
              ),
              Positioned(
                right: 0,
                child: IconButton.filled(
                  style: IconButton.styleFrom(
                    foregroundColor: theme.colorScheme.onSurfaceVariant,
                    backgroundColor: theme.colorScheme.surfaceVariant,
                  ),
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _controller.clear();
                    widget.onChanged?.call('');
                    widget.onSumitted?.call('');
                    FocusScope.of(context).requestFocus(FocusNode());
                    setState(() {});
                  },
                ),
              )
                  .animate(
                    target: _controller.text.isEmpty ? 0.0 : 1.0,
                  )
                  .scaleXY(
                    begin: 0.0,
                    end: 1.0,
                    curve: Curves.easeOut,
                  ),
            ],
          ),
        ),
        if (widget.onSumitted != null) ...[
          const SizedBox(
            width: 8,
          ),
          FilledButton.icon(
            onPressed: _controller.text.isEmpty
                ? null
                : () {
                    widget.onSumitted?.call(_controller.text);
                    FocusScope.of(context).requestFocus(FocusNode());
                    setState(() {});
                  },
            icon: const Icon(Icons.search),
            label: Text(l10n.search),
          ),
        ],
      ],
    );
  }
}
