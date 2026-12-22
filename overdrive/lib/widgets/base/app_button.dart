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

enum AppButtonStyle { gold, grey, glass, danger }

enum AppButtonSize { regular, compact }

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
  late final Animation<double> _dim;

  bool get _isDisabled => widget.onPressed == null || widget.isLoading;
  bool get _isIconOnly => widget.label == null;

  bool get _isCompact =>
      widget.size == AppButtonSize.compact ||
      widget.style == AppButtonStyle.glass;

  double get _height => _isCompact ? 44 : 52;

  double get _iconSize {
    if (!_isIconOnly) return _isCompact ? 17 : 19;
    if (widget.style == AppButtonStyle.glass) return 20;
    return _isCompact ? 18 : 22;
  }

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
    _dim = Tween<double>(begin: 0.0, end: 0.12).animate(curve);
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
    final look = _lookFor(context, widget.style, iconOnly: _isIconOnly);
    final radius = BorderRadius.circular(_height / 2);

    Widget button = Container(
      height: _height,
      width: _isIconOnly
          ? _height
          : (widget.fullWidth ? double.infinity : null),
      padding: _isIconOnly
          ? EdgeInsets.zero
          : EdgeInsets.symmetric(horizontal: _horizontalPadding),
      // With a label, an alignment would stretch the button to full width.
      alignment: _isIconOnly ? Alignment.center : null,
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

    if (look.highlight != null) {
      button = CustomPaint(
        foregroundPainter: _TopHighlightPainter(look.highlight!),
        child: button,
      );
    }

    if (look.blur) {
      button = ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(filter: _glassFilter, child: button),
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
                // Not a ColorFiltered: its layer would cancel the glass blur.
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    color: AppColors.black.withValues(alpha: _dim.value),
                    borderRadius: radius,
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
    return Icon(widget.icon, size: _iconSize, color: color);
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
          Icon(widget.icon, size: _iconSize, color: color),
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
    this.highlight,
    this.shadows = const [],
    this.blur = false,
  });

  final Color foreground;
  final Color? color;
  final Gradient? gradient;
  final BoxBorder? border;
  final Color? highlight;
  final List<BoxShadow> shadows;
  final bool blur;
}

_ButtonLook _lookFor(
  BuildContext context,
  AppButtonStyle style, {
  required bool iconOnly,
}) {
  final palette = context.palette;

  return switch (style) {
    AppButtonStyle.gold => const _ButtonLook(
      foreground: AppColors.onGold,
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.goldGradientTop, AppColors.goldGradientBottom],
      ),
      highlight: Color(0x73FFFFFF),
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
      highlight: palette.greyButtonHighlight,
      shadows: palette.greyButtonShadows,
    ),
    AppButtonStyle.glass => _ButtonLook(
      foreground: AppColors.white,
      color: const Color(0x80181816),
      border: Border.all(color: const Color(0x24FFFFFF)),
      blur: true,
    ),
    AppButtonStyle.danger when iconOnly => _ButtonLook(
      foreground: palette.danger,
      color: AppColors.dangerBackground,
    ),
    AppButtonStyle.danger => _ButtonLook(
      foreground: palette.danger,
      color: palette.greyButton,
      highlight: palette.greyButtonHighlight,
      shadows: palette.greyButtonShadows,
    ),
  };
}

// ── Helpers ───────────────────────────────────────────────────────────────

// Blur, then 1.5x saturation, as in the design.
final _glassFilter = ImageFilter.compose(
  outer: const ColorFilter.matrix([
    1.3935, -0.3575, -0.036, 0, 0, //
    -0.1065, 1.1425, -0.036, 0, 0, //
    -0.1065, -0.3575, 1.464, 0, 0, //
    0, 0, 0, 1, 0, //
  ]),
  inner: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
);

// Thin light line that follows the top edge of the pill.
class _TopHighlightPainter extends CustomPainter {
  const _TopHighlightPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final pill = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.height / 2),
    );
    final line = Path.combine(
      PathOperation.difference,
      Path()..addRRect(pill),
      Path()..addRRect(pill.shift(const Offset(0, 1))),
    );
    canvas.drawPath(line, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_TopHighlightPainter oldDelegate) =>
      oldDelegate.color != color;
}
