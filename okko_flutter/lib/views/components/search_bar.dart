import 'package:flutter/material.dart';

class SearchBarWidget extends StatefulWidget {
  final String text;
  final ValueChanged<String> onChanged;
  final bool isFocused;
  final ValueChanged<bool> onFocusChanged;
  final VoidCallback? onLocationPressed;

  const SearchBarWidget({
    super.key,
    required this.text,
    required this.onChanged,
    required this.isFocused,
    required this.onFocusChanged,
    this.onLocationPressed,
  });

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  late TextEditingController _controller;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.text);
    _focusNode = FocusNode();
    _focusNode.addListener(() {
      widget.onFocusChanged(_focusNode.hasFocus);
    });
  }

  @override
  void didUpdateWidget(covariant SearchBarWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.text != _controller.text) {
      _controller.text = widget.text;
    }
    if (widget.isFocused && !_focusNode.hasFocus) {
      _focusNode.requestFocus();
    } else if (!widget.isFocused && _focusNode.hasFocus) {
      _focusNode.unfocus();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  LinearGradient get _glowGradient => const LinearGradient(
        colors: [
          Color(0xFFFFD16C),
          Color(0xFF8CE6FA),
          Color(0xFFCC9EFF),
          Color(0xFFFFADE0),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final showGlow = widget.isFocused;

    return Container(
      decoration: BoxDecoration(
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: const Color(0xFFEB8FEB).withValues(alpha: 0.30),
                  blurRadius: 18,
                  offset: const Offset(0, 4),
                ),
                BoxShadow(
                  color: const Color(0xFF56DCF2).withValues(alpha: 0.22),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ]
            : [],
      ),
      child: AnimatedScale(
        scale: showGlow ? 1.01 : 1.0,
        duration: const Duration(milliseconds: 240),
        child: Container(
          padding: const EdgeInsets.all(2.2), // border width
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: showGlow ? _glowGradient : null,
            border: showGlow
                ? null
                : Border.all(color: Colors.white.withValues(alpha: 0.72), width: 1.0),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28 - 2.2),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 2.0),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: showGlow ? 0.38 : 0.16),
                borderRadius: BorderRadius.circular(28 - 2.2),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.search_rounded,
                    color: widget.isFocused
                        ? const Color(0xFF2E566A)
                        : Colors.black.withValues(alpha: 0.6),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      onChanged: widget.onChanged,
                      decoration: InputDecoration(
                        hintText: "Tìm kiếm chỗ ở gần bạn, homestay, hotel...",
                        hintStyle: TextStyle(
                          color: widget.isFocused
                              ? const Color(0xFF2E4D5C)
                              : Colors.black.withValues(alpha: 0.6),
                        ),
                        border: InputBorder.none,
                      ),
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  if (widget.text.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        widget.onChanged("");
                        _controller.clear();
                      },
                      child: Icon(
                        Icons.cancel_rounded,
                        color: Colors.black.withValues(alpha: 0.5),
                      ),
                    )
                  else
                    GestureDetector(
                      onTap: widget.onLocationPressed,
                      child: Icon(
                        Icons.my_location_rounded,
                        color: widget.isFocused
                            ? const Color(0xFF2E566A)
                            : Colors.black.withValues(alpha: 0.6),
                        size: 20,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
