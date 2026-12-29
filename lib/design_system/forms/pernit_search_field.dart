import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PernitSearchField extends StatefulWidget {
  final ValueChanged<String> onSearch;
  final String hintText;
  final String? labelText;
  final TextEditingController? controller;
  final EdgeInsetsGeometry? padding;
  final Duration debounceDuration;

  const PernitSearchField({
    super.key,
    required this.onSearch,
    this.controller,
    this.labelText,
    this.padding,
    this.hintText = '',
    this.debounceDuration = const Duration(milliseconds: 500),
  });

  @override
  State<PernitSearchField> createState() => _PernitSearchFieldState();
}

class _PernitSearchFieldState extends State<PernitSearchField> {
  TextEditingController? _owned;
  TextEditingController get _controller =>
      widget.controller ?? (_owned ??= TextEditingController());
  Timer? _debounce;

  @override
  void didUpdateWidget(PernitSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _debounce?.cancel();
      _owned?.dispose();
      _owned = null;
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _owned?.dispose();
    super.dispose();
  }

  void _changed(String value) {
    _debounce?.cancel();
    if (widget.debounceDuration == Duration.zero || value.isEmpty) {
      widget.onSearch(value);
      return;
    }
    _debounce = Timer(widget.debounceDuration, () {
      if (_controller.text == value) widget.onSearch(value.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: widget.padding ?? EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),
      child: TextField(
        controller: _controller,
        onChanged: _changed,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          labelText: widget.labelText,
          hintText: widget.hintText.isEmpty ? null : widget.hintText,
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: _controller,
            builder: (context, value, _) => value.text.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).clearButtonTooltip,
                    icon: const Icon(Icons.clear_rounded),
                    onPressed: () {
                      _controller.clear();
                      _changed('');
                    },
                  ),
          ),
        ),
      ),
    );
  }
}
