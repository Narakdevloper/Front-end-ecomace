import 'package:ecomace_app/core/theme/auth_theme.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// Reusable search field placed directly under [AppHeader].
///
/// Pure presentation component: it owns no search/business logic itself.
/// The parent screen supplies the [controller] and reacts to [onChanged]
/// / [onSubmitted] with its own (existing) search/filtering logic.
class ProductSearchField extends StatefulWidget {
  const ProductSearchField({
    super.key,
    required this.controller,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.hintText = 'Search for products...',
    this.trailing,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String hintText;

  /// Optional trailing action (e.g. an existing filter button). Only pass
  /// this if the screen already has real filter functionality to attach —
  /// omit it otherwise so no fake action is shown.
  final Widget? trailing;

  @override
  State<ProductSearchField> createState() => _ProductSearchFieldState();
}

class _ProductSearchFieldState extends State<ProductSearchField> {
  final _fallbackFocusNode = FocusNode();
  late FocusNode _focusNode;
  bool _isFocused = false;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _hasText = widget.controller.text.isNotEmpty;
    _focusNode = widget.focusNode ?? _fallbackFocusNode;
    _focusNode.addListener(_handleFocusChange);
    widget.controller.addListener(_handleTextChange);
  }

  @override
  void didUpdateWidget(covariant ProductSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      _focusNode.removeListener(_handleFocusChange);
      _focusNode = widget.focusNode ?? _fallbackFocusNode;
      _focusNode.addListener(_handleFocusChange);
      _isFocused = _focusNode.hasFocus;
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    widget.controller.removeListener(_handleTextChange);
    _fallbackFocusNode.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    setState(() => _isFocused = _focusNode.hasFocus);
  }

  void _handleTextChange() {
    final hasText = widget.controller.text.isNotEmpty;
    if (hasText != _hasText) {
      setState(() => _hasText = hasText);
    }
  }

  void _clearText() {
    widget.controller.clear();
    widget.onChanged?.call('');
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      height: 48,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        // Keep the field on its themed fill while focused too. Switching to
        // the card surface made it flash white in light mode and look unlike
        // the surrounding dark surfaces in dark mode.
        color: AuthTheme.fieldFill,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: _isFocused
              ? AuthTheme.accent
              : AuthTheme.accentLight.withValues(alpha: 0.28),
          width: _isFocused ? 1.6 : 1,
        ),
        boxShadow: _isFocused
            ? [
                BoxShadow(
                  color: AuthTheme.accent.withValues(alpha: 0.14),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : [],
      ),
      child: Row(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, anim) =>
                ScaleTransition(scale: anim, child: child),
            child: Icon(
              PhosphorIcons.magnifyingGlass(),
              key: ValueKey(_isFocused),
              size: 19,
              color: _isFocused ? AuthTheme.accent : AuthTheme.textMuted,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: _focusNode,
              onChanged: widget.onChanged,
              onSubmitted: widget.onSubmitted,
              textInputAction: TextInputAction.search,
              style: AuthTheme.body,
              cursorColor: AuthTheme.accent,
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                border: InputBorder.none,
                hintText: widget.hintText,
                hintStyle: AuthTheme.body.copyWith(color: AuthTheme.textMuted),
              ),
            ),
          ),

          // ✅ Clear button — បង្ហាញតែពេលមាន text, animate in/out
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder: (child, anim) =>
                ScaleTransition(scale: anim, child: child),
            child: _hasText
                ? GestureDetector(
                    key: const ValueKey('clear'),
                    onTap: _clearText,
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: AuthTheme.textMuted.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        PhosphorIcons.x(),
                        size: 13,
                        color: AuthTheme.textMuted,
                      ),
                    ),
                  )
                : const SizedBox(key: ValueKey('empty'), width: 0, height: 0),
          ),

          if (widget.trailing != null) ...[
            const SizedBox(width: 8),
            widget.trailing!,
          ],
        ],
      ),
    );
  }
}
