/*
 ##
 ## OverDrive 2026
 ## All Technical rights reserved
 ##
 ## [throttle_brake.dart] - Telemetry widget displaying throttle and brake pedal inputs as animated percentage bars.
 ##
 */

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import 'telemetry_item_actions.dart';
import 'telemetry_mock_data.dart';
import 'telemetry_widget_menu.dart';
import 'telemetry_widget_style.dart';

import '../../core/di/telemetry_di.dart';
import '../../domain/championship/driver.dart';
import 'telemetry_playback_controller.dart';
// Throttle and brake are mutually exclusive in the simulator; the widget
// renders both channels simultaneously to highlight partial overlap states.

class ThrottleBrake extends StatefulWidget {
    const ThrottleBrake({
        this.initialDriverId = 'VER',
        this.sessionId,
        this.drivers = const [],
        super.key,
    });

    final String initialDriverId;
    final String? sessionId;
    final List<Driver> drivers;

    @override
    State<ThrottleBrake> createState() => _ThrottleBrakeState();
}

class _ThrottleBrakeState extends State<ThrottleBrake> {
    late String _driverId;

    final TelemetryDependencyProvider _telemetryProvider =
        TelemetryDependencyProvider();

    List<dynamic> _samples = [];

    bool _isLoading = false;
    String? _apiError;

    int _loadRequestId = 0;

    int? get _selectedDriverNumber {
        final searchTerm = switch (_driverId) {
            'VER' => 'verstappen',
            'LEC' => 'leclerc',
            'NOR' => 'norris',
            _ => _driverId.toLowerCase(),
        };

        for (final driver in widget.drivers) {
            if (driver.fullName.toLowerCase().contains(searchTerm)) {
                return driver.driverNumber;
            }
        }

        return null;
    }

    @override
    void initState() {
        super.initState();
        _driverId = widget.initialDriverId;
        _loadApiEngine();
    }

    @override
    void didUpdateWidget(covariant ThrottleBrake oldWidget) {
        super.didUpdateWidget(oldWidget);

        if (oldWidget.sessionId != widget.sessionId ||
            oldWidget.drivers != widget.drivers) {
            _loadApiEngine();
        }
    }

    
Future<void> _loadApiEngine() async {
    final requestId = ++_loadRequestId;
    final sessionId = widget.sessionId;
    final driverNumber = _selectedDriverNumber;

    debugPrint('[ThrottleBrake] sessionId: $sessionId');
    debugPrint('[ThrottleBrake] driverNumber: $driverNumber');

    if (sessionId == null ||
        sessionId.isEmpty ||
        driverNumber == null) {
        setState(() {
            _samples = [];
            _isLoading = false;
            _apiError = null;
        });
        return;
    }

    setState(() {
        _samples = [];
        _isLoading = true;
        _apiError = null;
    });

    try {
        final telemetry = await _telemetryProvider
            .getTelemetryEngineUseCase(
                sessionId: sessionId,
                driverNumber: driverNumber,
            );

        if (!mounted || requestId != _loadRequestId) {
            return;
        }

        if (telemetry.isEmpty) {
            setState(() {
                _samples = [];
                _isLoading = false;
                _apiError = 'No engine data';
            });
            return;
        }

        final samples = [...telemetry];

        samples.sort((a, b) {
            final timeA = a.timestamp ??
                DateTime.fromMillisecondsSinceEpoch(0);
            final timeB = b.timestamp ??
                DateTime.fromMillisecondsSinceEpoch(0);

            return timeA.compareTo(timeB);
        });

        final playback =
            context.read<TelemetryPlaybackController>();

        playback.startIfNeeded(
            TelemetryPlaybackController.parseTimestamp(
                samples.first.timestamp,
            ),
        );

        setState(() {
            _samples = samples;
            _isLoading = false;
            _apiError = null;
        });
    } catch (error) {
        if (!mounted || requestId != _loadRequestId) {
            return;
        }

        setState(() {
            _samples = [];
            _isLoading = false;
            _apiError = 'API unavailable';
        });

        debugPrint(
            '[ThrottleBrake] Error loading engine telemetry: $error',
        );
    }
}

@override
void dispose() {
    _loadRequestId++;
    super.dispose();
}

    void _showMenu(BuildContext context) {
        final actions = TelemetryItemActions.maybeOf(context);

        showTelemetryWidgetMenu(
            context,
            widgetLabel: 'Throttle / Brake',
            currentDriverId: _driverId,
            onDriverSelected: (id) {
                setState(() => _driverId = id);
                _loadApiEngine();
            },
            onReset: actions?.onReset,
            onRemove: actions?.onRemove,
        );
    }

    @override
    Widget build(BuildContext context) {

final mockData =
    context.watch<TelemetrySimulator>().getSnapshot(_driverId);

final playback = context.watch<TelemetryPlaybackController>();

final apiSample = playback.sampleAt<dynamic>(
    _samples,
    (sample) => TelemetryPlaybackController.parseTimestamp(
        sample.timestamp,
    ),
);

// API percentages are converted to fractions between 0.0 and 1.0.
final throttle = apiSample?.throttlePercent == null
    ? mockData.throttle
    : (apiSample!.throttlePercent! / 100.0)
        .clamp(0.0, 1.0)
        .toDouble();

final brake = apiSample?.brakePercent == null
    ? mockData.brake
    : (apiSample!.brakePercent! / 100.0)
        .clamp(0.0, 1.0)
        .toDouble();


        return GestureDetector(
            onTap: () => _showMenu(context),
            child: TelemetryCard(
                child: LayoutBuilder(
                    builder: (context, constraints) {
                        final mode = telemetryMode(
                            constraints.maxWidth,
                            constraints.maxHeight,
                        );

                        return Padding(
                            padding: const EdgeInsets.all(12),
                            child: mode == TelemetryMode.small
                                ? _SmallPedals(
                                    data: mockData,
                                    driverId: _driverId,
                                    throttle: throttle,
                                    brake: brake,
                                )
                                : _LargePedals(
                                    data: mockData,
                                    driverId: _driverId,
                                    throttle: throttle,
                                    brake: brake,
                                ),
                        );
                    },
                ),
            ),
        );
    }
}


// ── Small ─────────────────────────────────────────────────────────────────────

class _SmallPedals extends StatelessWidget {
  const _SmallPedals({
    required this.data, 
    required this.driverId,
    required this.brake,  
    required this.throttle,
  });
  final TelemetrySnapshot data;
  final String driverId;
  final double brake;
  final double throttle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TelemetryHeader(label: 'PEDALS', driverId: driverId),
        const Spacer(),
        _PedalRow(label: 'THR', value: throttle, color: AppColors.green, barHeight: 8),
        const SizedBox(height: 10),
        _PedalRow(label: 'BRK', value: brake, color: AppColors.red, barHeight: 8),
        const Spacer(),
      ],
    );
  }
}

// ── Large ─────────────────────────────────────────────────────────────────────

class _LargePedals extends StatelessWidget {
  const _LargePedals({
    required this.data, 
    required this.driverId,
    required this.brake,
    required this.throttle,
  });
  final TelemetrySnapshot data;
  final String driverId;
  final double brake;
  final double throttle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TelemetryHeader(label: 'PEDALS', driverId: driverId),
        const Spacer(),
        _PedalBlock(label: 'THROTTLE', value: throttle, color: AppColors.green),
        const SizedBox(height: 16),
        _PedalBlock(label: 'BRAKE', value: brake, color: AppColors.red),
        const Spacer(),
      ],
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

/// Compact single-line pedal: label | bar | value
class _PedalRow extends StatelessWidget {
  const _PedalRow({
    required this.label,
    required this.value,
    required this.color,
    required this.barHeight,
  });
  final String label;
  final double value;
  final Color color;
  final double barHeight;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 30,
          child: Text(
            label,
            style: AppTextStyles.caption(
              color: AppColors.textMuted,
            ).copyWith(fontSize: 9),
          ),
        ),
        Expanded(
          child: TelemetryBar(
            fraction: value,
            color: color,
            height: barHeight,
            trackColor: color.withValues(alpha: 0.12),
          ),
        ),
        const SizedBox(width: 6),
        SizedBox(
          width: 30,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: value * 100),
            duration: const Duration(milliseconds: 220),
            builder: (_, v, _) => Text(
              '${v.toInt()}%',
              textAlign: TextAlign.right,
              style: AppTextStyles.caption(
                color: color,
              ).copyWith(fontSize: 10, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }
}

/// Full-width pedal block with label + percentage above a tall bar
class _PedalBlock extends StatelessWidget {
  const _PedalBlock({
    required this.label,
    required this.value,
    required this.color,
  });
  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: AppTextStyles.caption(
                color: AppColors.textMuted,
              ).copyWith(fontSize: 9, letterSpacing: 0.5),
            ),
            const Spacer(),
            SizedBox(
              width: 52,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(end: value * 100),
                duration: const Duration(milliseconds: 220),
                builder: (_, v, _) => Text(
                  '${v.toInt()}%',
                  textAlign: TextAlign.right,
                  style: AppTextStyles.bodyBold(
                    color: color,
                  ).copyWith(fontSize: 15),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        TelemetryBar(
          fraction: value,
          color: color,
          height: 12,
          trackColor: color.withValues(alpha: 0.10),
          radius: 3,
        ),
      ],
    );
  }
}
