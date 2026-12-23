/*
 ##
 ## OverDrive 2026
 ## All Technical rights reserved
 ##
 ## app_text_field.dart - Themed text input field with label, hint, and validation error display.
 ##
 */

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'error_message.dart';

const double _kMinHeight = 54;
const double _kRadius = 18;
const double _kPadding = 18;
const double _kBorderWidth = 1.5;

/// Text field with its [label] always visible above, and an error below.
class AppTextField extends StatefulWidget {
  const AppTextField({
    required this.placeholder,
    this.label,
    this.controller,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.errorMessage,
    this.leadingIcon,
    this.onClear,
    this.onChanged,
    super.key,
  });

  final String placeholder;
  final String? label;
  final TextEditingController? controller;
  final bool obscureText;
  final TextInputType keyboardType;
  final String? errorMessage;
  final IconData? leadingIcon;
  final VoidCallback? onClear;
  final ValueChanged<String>? onChanged;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  TextEditingController? _ownedController;
  late final FocusNode _focusNode;

  TextEditingController get _controller =>
      widget.controller ?? _ownedController!;

  bool get _hasError =>
      widget.errorMessage != null && widget.errorMessage!.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _ownedController = widget.controller == null
        ? TextEditingController()
        : null;
    _focusNode = FocusNode()..addListener(_handleVisualStateChange);
    _controller.addListener(_handleVisualStateChange);
  }

  @override
  void didUpdateWidget(covariant AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_handleVisualStateChange);
      if (oldWidget.controller == null) {
        _ownedController?.dispose();
      }
      _ownedController = widget.controller == null
          ? TextEditingController()
          : null;
      _controller.addListener(_handleVisualStateChange);
    }
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_handleVisualStateChange)
      ..dispose();
    _controller.removeListener(_handleVisualStateChange);
    _ownedController?.dispose();
    super.dispose();
  }

  void _handleVisualStateChange() {
    if (mounted) {
      setState(() {});
    }
  }

  void _handleClear() {
    _controller.clear();
    widget.onClear?.call();
    widget.onChanged?.call('');
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final label = widget.label;
    final borderColor = _hasError
        ? palette.danger
        : _focusNode.hasFocus
        ? AppColors.goldFocus
        : palette.surface2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          // Read by VoiceOver as the name of the field instead.
          ExcludeSemantics(
            child: Text(
              label,
              style: AppTextStyles.bodyBold(color: palette.textPrimary)
                  .copyWith(
                    fontFamily: 'Helvetica Neue',
                    letterSpacing: 0,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          constraints: const BoxConstraints(minHeight: _kMinHeight),
          decoration: BoxDecoration(
            color: palette.surface2,
            borderRadius: BorderRadius.circular(_kRadius),
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(_kRadius),
            border: Border.all(color: borderColor, width: _kBorderWidth),
          ),
          child: Semantics(label: label, child: _buildInput(palette)),
        ),
        if (_hasError)
          Padding(
            padding: const EdgeInsets.fromLTRB(_kPadding, 10, _kPadding, 0),
            child: ErrorMessage(message: widget.errorMessage!),
          ),
      ],
    );
  }

  Widget _buildInput(AppPalette palette) {
    final textStyle = AppTextStyles.body().copyWith(
      fontSize: 17,
      fontFamily: 'Helvetica Neue',
      letterSpacing: 0,
    );
    final leadingIcon = widget.leadingIcon;
    final showClear = widget.onClear != null && _controller.text.isNotEmpty;

    return CupertinoTextField(
      controller: _controller,
      focusNode: _focusNode,
      obscureText: widget.obscureText,
      keyboardType: widget.keyboardType,
      keyboardAppearance: Theme.of(context).brightness,
      cursorColor: palette.goldText,
      style: textStyle.copyWith(color: palette.textPrimary),
      placeholder: widget.placeholder,
      placeholderStyle: textStyle.copyWith(color: palette.textSecondary),
      padding: EdgeInsets.fromLTRB(
        leadingIcon == null ? _kPadding : 10,
        14,
        showClear ? 0 : _kPadding,
        14,
      ),
      decoration: null,
      prefix: leadingIcon == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(left: _kPadding),
              child: Icon(leadingIcon, size: 20, color: palette.textSecondary),
            ),
      suffix: showClear ? _buildClearButton(palette) : null,
      onChanged: widget.onChanged,
    );
  }

  Widget _buildClearButton(AppPalette palette) {
    return Semantics(
      button: true,
      label: MaterialLocalizations.of(context).clearButtonTooltip,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _handleClear,
        child: SizedBox.square(
          dimension: 44,
          child: Icon(
            Icons.close_rounded,
            size: 18,
            color: palette.textSecondary,
          ),
        ),
      ),
    );
  }
}
