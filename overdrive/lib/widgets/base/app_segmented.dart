/*
 ##
 ## OverDrive 2026
 ## All Technical rights reserved
 ##
 ## app_segmented.dart - Segmented control to switch views or filter a list.
 ##
 */

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../../core/theme/app_theme.dart';

enum AppSegmentedSize { regular, small }

const double _kInset = 3;
const double _kGap = 2;
const double _kOptionPadding = 11;

const _kSpring = SpringDescription(mass: 0.8, stiffness: 280, damping: 20);

// Extra thumb width halfway through a slide.
const double _kStretch = 16;

// ── AppSegmented ──────────────────────────────────────────────────────────

/// Two to four views of the same content. Use [AppSegmentedSize.small] to
/// filter a list, with the "show all" option first.
class AppSegmented extends StatefulWidget {
  const AppSegmented({
    required this.options,
    required this.selected,
    required this.onChanged,
    this.size = AppSegmentedSize.regular,
    super.key,
  }) : assert(
         selected >= 0 && selected < options.length,
         'selected must be the index of an option.',
       );

  final List<String> options;
  final int selected;
  final ValueChanged<int> onChanged;
  final AppSegmentedSize size;

  @override
  State<AppSegmented> createState() => _AppSegmentedState();
}

class _AppSegmentedState extends State<AppSegmented>
    with SingleTickerProviderStateMixin {
  // Progress of the thumb from [_from] (0) to the selected option (1).
  late final AnimationController _slide;

  // Thumb position on screen, and where the current slide started.
  _Span _thumb = const _Span(0, 0);
  _Span _from = const _Span(0, 0);

  bool get _isSmall => widget.size == AppSegmentedSize.small;

  double get _optionHeight => _isSmall ? 36 : 38;

  // The small size is 42 high: 1 more on each side keeps a 44 touch target.
  double get _touchMargin => _isSmall ? 1 : 0;

  TextStyle get _textStyle =>
      AppTextStyles.body().copyWith(fontSize: _isSmall ? 14 : 15);

  @override
  void initState() {
    super.initState();
    _slide = AnimationController.unbounded(vsync: this, value: 1);
  }

  @override
  void didUpdateWidget(AppSegmented oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected == widget.selected) return;

    _from = _thumb;
    if (MediaQuery.disableAnimationsOf(context)) {
      _slide.value = 1;
    } else {
      _slide.animateWith(SpringSimulation(_kSpring, 0, 1, 0));
    }
  }

  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final options = widget.options;

    return LayoutBuilder(
      builder: (context, constraints) {
        final widths = _optionWidths(context, constraints.maxWidth);

        return Stack(
          children: [
            Positioned.fill(
              top: _touchMargin,
              bottom: _touchMargin,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: context.palette.well,
                  shape: const StadiumBorder(),
                ),
              ),
            ),
            AnimatedBuilder(
              animation: _slide,
              builder: (context, thumb) {
                _thumb = _thumbAt(_slide.value.clamp(0.0, 1.0), widths);
                return Positioned(
                  left: _thumb.left,
                  width: _thumb.width,
                  top: _kInset + _touchMargin,
                  bottom: _kInset + _touchMargin,
                  child: thumb!,
                );
              },
              child: const _Thumb(),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: _kInset),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: _kGap,
                children: [
                  for (final (index, label) in options.indexed)
                    SizedBox(
                      width: widths[index],
                      child: _Option(
                        label: label,
                        isSelected: index == widget.selected,
                        height: _optionHeight,
                        verticalMargin: _kInset + _touchMargin,
                        textStyle: _textStyle,
                        onTap: () {
                          if (index != widget.selected) {
                            widget.onChanged(index);
                          }
                        },
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  // The thumb slides to the selected option and stretches on the way,
  // without leaving the control.
  _Span _thumbAt(double progress, List<double> widths) {
    var target = _kInset;
    for (var i = 0; i < widget.selected; i++) {
      target += widths[i] + _kGap;
    }
    if (progress == 1) return _Span(target, widths[widget.selected]);

    final stretch = _kStretch * math.sin(math.pi * progress);
    final end =
        _kInset + widths.reduce((a, b) => a + b) + _kGap * (widths.length - 1);
    final left = lerpDouble(_from.left, target, progress)! - stretch / 2;
    final width =
        lerpDouble(_from.width, widths[widget.selected], progress)! + stretch;

    return _Span(
      math.max(_kInset, math.min(left, end - width)),
      math.min(width, end - _kInset),
    );
  }

  // Each option fits its label, then the free space is shared equally.
  List<double> _optionWidths(BuildContext context, double maxWidth) {
    final options = widget.options;
    final natural = [for (final label in options) _labelWidth(context, label)];
    if (maxWidth.isInfinite) return natural;

    final total = natural.reduce((a, b) => a + b);
    final available = math.max(
      0.0,
      maxWidth - 2 * _kInset - _kGap * (options.length - 1),
    );
    if (total > available) {
      return [for (final width in natural) width * available / total];
    }
    final extra = (available - total) / options.length;
    return [for (final width in natural) width + extra];
  }

  // Measured in bold so widths do not move when the selection changes.
  double _labelWidth(BuildContext context, String label) {
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: DefaultTextStyle.of(
          context,
        ).style.merge(_textStyle).copyWith(fontWeight: FontWeight.w700),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width.ceilToDouble() + 2 * _kOptionPadding;
  }
}

class _Span {
  const _Span(this.left, this.width);

  final double left;
  final double width;
}

class _Thumb extends StatelessWidget {
  const _Thumb();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: context.palette.thumb,
        shape: const StadiumBorder(),
        shadows: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
        ],
      ),
    );
  }
}

// ── Option ────────────────────────────────────────────────────────────────

class _Option extends StatelessWidget {
  const _Option({
    required this.label,
    required this.isSelected,
    required this.height,
    required this.verticalMargin,
    required this.textStyle,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final double height;
  final double verticalMargin;
  final TextStyle textStyle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: isSelected,
        inMutuallyExclusiveGroup: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: verticalMargin),
            child: Container(
              constraints: BoxConstraints(minHeight: height),
              padding: const EdgeInsets.symmetric(horizontal: _kOptionPadding),
              child: AnimatedDefaultTextStyle(
                duration: Duration(milliseconds: reduceMotion ? 0 : 200),
                style: textStyle.copyWith(
                  color: isSelected
                      ? palette.textPrimary
                      : palette.textSecondary,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                child: Center(heightFactor: 1, child: Text(label)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
