/*
 ##
 ## OverDrive 2026
 ## All Technical rights reserved
 ##
 ## app_switch.dart - On/off switch for a setting applied right away.
 ##
 */

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

const Size _kTrackSize = Size(58, 38);
const double _kThumbSize = 32;
const double _kThumbInset = 3;
const double _kTouchHeight = 44;

// ── AppSwitch ─────────────────────────────────────────────────────────────

/// On/off switch, gold when on. Pass [label] to show a text on its left, or
/// [semanticLabel] to name it for VoiceOver when the text is elsewhere.
class AppSwitch extends StatelessWidget {
  const AppSwitch({
    required this.value,
    required this.onChanged,
    this.label,
    this.semanticLabel,
    super.key,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String? label;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final track = _SwitchTrack(value: value, onChanged: onChanged);

    return MergeSemantics(
      child: Semantics(
        enabled: true,
        toggled: value,
        label: semanticLabel,
        child: label == null
            ? track
            : Row(
                children: [
                  Expanded(
                    child: Text(
                      label!,
                      style:
                          AppTextStyles.body(
                            color: context.palette.textPrimary,
                          ).copyWith(
                            fontFamily: 'Helvetica Neue',
                            letterSpacing: 0,
                          ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  track,
                ],
              ),
      ),
    );
  }
}

// ── Track ─────────────────────────────────────────────────────────────────

class _SwitchTrack extends StatelessWidget {
  const _SwitchTrack({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: Padding(
        // The track is 38 high: this keeps a 44 touch target.
        padding: EdgeInsets.symmetric(
          vertical: (_kTouchHeight - _kTrackSize.height) / 2,
        ),
        child: AnimatedContainer(
          duration: Duration(milliseconds: reduceMotion ? 0 : 250),
          curve: Curves.ease,
          width: _kTrackSize.width,
          height: _kTrackSize.height,
          padding: const EdgeInsets.all(_kThumbInset),
          decoration: ShapeDecoration(
            color: value ? AppColors.goldLink : context.palette.surface2,
            shape: const StadiumBorder(),
          ),
          child: AnimatedAlign(
            duration: Duration(milliseconds: reduceMotion ? 0 : 280),
            curve: const Cubic(0.3, 1.1, 0.4, 1),
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: const _Thumb(),
          ),
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb();

  @override
  Widget build(BuildContext context) {
    return const SizedBox.square(
      dimension: _kThumbSize,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Color(0x59000000),
              blurRadius: 4,
              offset: Offset(0, 1),
            ),
          ],
        ),
      ),
    );
  }
}
