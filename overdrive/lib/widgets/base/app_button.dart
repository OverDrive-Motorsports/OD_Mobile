/*
 ##
 ## OverDrive 2026
 ## All Technical rights reserved
 ##
 ## app_button.dart - Pill button in gold, grey, glass and danger styles.
 ##
 */

import 'dart:ui';

import 'package:flutter/cupertino.dart';

import '../../core/theme/app_theme.dart';

enum AppButtonStyle {
  gold,
  grey,
  glass,
  danger,
}

enum AppButtonSize {
  regular,
  compact,
}

// ── AppButton ─────────────────────────────────────────────────────────────

/// Pill button. Gold by default: use it for the main action of the screen.
class AppButton extends StatefulWidget {
  const AppButton({
    this.label,
    required this.onPressed,
    this.icon,
    this.style = AppButtonStyle.gold,
    this.size = AppButtonSize.regular,
    this.semanticLabel,
    this.isLoading = false,
    this.fullWidth = false,
    super.key,
  }) : assert(
         label != null || icon != null,
         'Provide a label, an icon, or both.',
       );

  final String? label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool fullWidth;
  final AppButtonStyle style;
  final AppButtonSize size;
  final String? semanticLabel;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;
  late final Animation<double> _brightness;

  bool get _isDisabled => widget.onPressed == null || widget.isLoading;
  bool get _isIconOnly => widget.label == null;

  bool get _isCompact =>
      widget.size == AppButtonSize.compact ||
      widget.style == AppButtonStyle.glass;

  double get _height => _isCompact ? 44 : 52;

  double get _horizontalPadding => _isCompact ? 16 : 20;

  TextStyle _textStyle(Color color) => _isCompact
      ? AppTextStyles.buttonLabelCompact(color: color)
      : AppTextStyles.buttonLabel(color: color);

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
    final curve = CurvedAnimation(
      parent: _ctrl,
      curve: const Cubic(0.2, 0.8, 0.2, 1),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.965).animate(curve);
    _brightness = Tween<double>(begin: 0.0, end: -0.12).animate(curve);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) {
    if (_isDisabled) return;
    _ctrl.forward();
  }

  void _onTapUp(TapUpDetails _) => _ctrl.reverse();
  void _onTapCancel() => _ctrl.reverse();

  @override
  Widget build(BuildContext context) {
    final look = _lookFor(context, widget.style);
    final radius = BorderRadius.circular(_height / 2);

    Widget button = Container(
      height: _height,
      width: _isIconOnly
          ? _height
          : (widget.fullWidth ? double.infinity : null),
      padding: _isIconOnly
          ? EdgeInsets.zero
          : EdgeInsets.symmetric(horizontal: _horizontalPadding),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: look.color,
        gradient: look.gradient,
        border: look.border,
        borderRadius: radius,
        boxShadow: look.shadows,
      ),
      child: _isIconOnly
          ? _buildIconContent(look.foreground)
          : _buildLabelContent(look.foreground),
    );

    if (look.blur) {
      button = ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: button,
        ),
      );
    }

    return Semantics(
      button: true,
      enabled: !_isDisabled,
      label: widget.semanticLabel,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        opacity: _isDisabled ? 0.38 : 1.0,
        child: GestureDetector(
          onTapDown: _onTapDown,
          onTapUp: _onTapUp,
          onTapCancel: _onTapCancel,
          onTap: _isDisabled ? null : widget.onPressed,
          child: AnimatedBuilder(
            animation: _ctrl,
            builder: (context, child) {
              return Transform.scale(
                scale: _scale.value,
                child: ColorFiltered(
                  colorFilter: ColorFilter.matrix(
                    _brightnessMatrix(_brightness.value),
                  ),
                  child: child,
                ),
              );
            },
            child: button,
          ),
        ),
      ),
    );
  }

  Widget _buildIconContent(Color color) {
    if (widget.isLoading) {
      return CupertinoActivityIndicator(radius: 9, color: color);
    }
    return Icon(widget.icon, size: 20, color: color);
  }

  Widget _buildLabelContent(Color color) {
    return Row(
      mainAxisSize: widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.isLoading) ...[
          CupertinoActivityIndicator(radius: 9, color: color),
          const SizedBox(width: 9),
        ] else if (widget.icon != null) ...[
          Icon(widget.icon, size: 18, color: color),
          const SizedBox(width: 9),
        ],
        Flexible(
          child: Text(
            widget.label!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _textStyle(color),
          ),
        ),
      ],
    );
  }
}

// ── Looks ─────────────────────────────────────────────────────────────────

class _ButtonLook {
  const _ButtonLook({
    required this.foreground,
    this.color,
    this.gradient,
    this.border,
    this.shadows = const [],
    this.blur = false,
  });

  final Color foreground;
  final Color? color;
  final Gradient? gradient;
  final BoxBorder? border;
  final List<BoxShadow> shadows;
  final bool blur;
}

_ButtonLook _lookFor(BuildContext context, AppButtonStyle style) {
  final palette = context.palette;

  return switch (style) {
    AppButtonStyle.gold => const _ButtonLook(
      foreground: AppColors.onGold,
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.goldGradientTop, AppColors.goldGradientBottom],
      ),
      shadows: [
        BoxShadow(
          color: Color(0x38000000),
          blurRadius: 18,
          offset: Offset(0, 6),
        ),
      ],
    ),
    AppButtonStyle.grey => _ButtonLook(
      foreground: palette.textPrimary,
      color: palette.greyButton,
    ),
    AppButtonStyle.glass => _ButtonLook(
      foreground: AppColors.white,
      color: const Color(0x80181816),
      border: Border.all(color: const Color(0x24FFFFFF)),
      blur: true,
    ),
    AppButtonStyle.danger => _ButtonLook(
      foreground: AppColors.danger,
      color: palette.greyButton,
    ),
  };
}

// ── Helpers ───────────────────────────────────────────────────────────────

/// Returns a 5×4 color matrix that shifts brightness by [delta] (−1…+1).
List<double> _brightnessMatrix(double delta) {
  final v = 1.0 + delta;
  return [v, 0, 0, 0, 0, 0, v, 0, 0, 0, 0, 0, v, 0, 0, 0, 0, 0, 1, 0];
}
