/*
 ##
 ## OverDrive 2026
 ## All Technical rights reserved
 ##
 ## [gear_rpm.dart] - Telemetry widget showing current gear and RPM bar with a coloured redline zone.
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
// ── RPM thresholds — redline at 13 500; absolute max at 15 000 rpm ──────────

const int _kRpmRedline = 13500;
const int _kRpmMax = 15000;

Color _rpmColor(int rpm) {
  if (rpm >= _kRpmRedline) return AppColors.red;
  if (rpm >= 11000) return const Color(0xFFFF8C00);
  return AppColors.white.withValues(alpha: 0.60);
}

class GearRpm extends StatefulWidget {
  const GearRpm({
    this.initialDriverId = 'VER', 
    this.sessionId,
    this.drivers = const [],
    super.key});

  final String initialDriverId;
  final String? sessionId;
  final List<Driver> drivers;

  @override
  State<GearRpm> createState() => _GearRpmState();
}

class _GearRpmState extends State<GearRpm> {
    late String _driverId;

    final TelemetryDependencyProvider _telemetryProvider =
        TelemetryDependencyProvider();

    int? _apiGear;
    int? _apiRpm;
    bool _isLoading = false;
    String? _apiError;

    List<dynamic> _samples = [];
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
    void didUpdateWidget(covariant GearRpm oldWidget) {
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

    debugPrint('[GearRpm] sessionId: $sessionId');
    debugPrint('[GearRpm] driverNumber: $driverNumber');

    if (sessionId == null ||
        sessionId.isEmpty ||
        driverNumber == null) {
        setState(() {
            _samples = [];
            _apiGear = null;
            _apiRpm = null;
            _isLoading = false;
            _apiError = null;
        });
        return;
    }

    setState(() {
        _samples = [];
        _apiGear = null;
        _apiRpm = null;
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
            _apiGear = null;
            _apiRpm = null;
            _isLoading = false;
            _apiError = 'API unavailable';
        });

        debugPrint(
            '[GearRpm] Error loading engine telemetry: $error',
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
            widgetLabel: 'Gear & RPM',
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

        // Use the shared playback timeline to select synchronized telemetry.
        final playback = context.watch<TelemetryPlaybackController>();

        final apiSample = playback.sampleAt<dynamic>(
            _samples,
            (sample) => TelemetryPlaybackController.parseTimestamp(
                sample.timestamp,
            ),
        );

        // Use API values when available; otherwise retain the existing mock.
        final gear = apiSample?.gear ?? mockData.gear;
        final rpm = apiSample?.rpm?.round() ?? mockData.rpm;
        final rpmColor = _rpmColor(rpm);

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
                                ? _SmallGear(
                                    data: mockData,
                                    driverId: _driverId,
                                    rpmColor: rpmColor,
                                    gear: gear,
                                    rpm: rpm,
                                )
                                : _LargeGear(
                                    data: mockData,
                                    driverId: _driverId,
                                    rpmColor: rpmColor,
                                    gear: gear,
                                    rpm: rpm,
                                ),
                        );
                    },
                ),
            ),
        );
    }
}

// ── Small ─────────────────────────────────────────────────────────────────────

class _SmallGear extends StatelessWidget {
  const _SmallGear({
    required this.data, 
    required this.driverId, 
    required this.rpmColor,
    required this.gear,
    required this.rpm,
  });
  final TelemetrySnapshot data;
  final String driverId;
  final Color rpmColor;
  final int gear;
  final int rpm;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TelemetryHeader(label: 'GEAR', driverId: driverId),
        Expanded(
          child: Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: gear.toDouble()),
              duration: const Duration(milliseconds: 120),
              builder: (_, v, _) => Text(
                v.round().toString(),
                style: AppTextStyles.display(color: AppColors.textPrimary)
                    .copyWith(
                      fontSize: 56,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -3,
                    ),
              ),
            ),
          ),
        ),
        Row(
          children: [
            Text(
              'RPM',
              style: AppTextStyles.caption(
                color: AppColors.textMuted,
              ).copyWith(fontSize: 9),
            ),
            const Spacer(),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: AppTextStyles.caption(color: rpmColor).copyWith(fontSize: 9, fontWeight: FontWeight.w600),
              child: Text('${(rpm / 1000).toStringAsFixed(1)}k'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        TelemetryBar(fraction: rpm / _kRpmMax, color: rpmColor),
      ],
    );
  }
}

// ── Large ─────────────────────────────────────────────────────────────────────

class _LargeGear extends StatelessWidget {
  const _LargeGear({
    required this.data, 
    required this.driverId, 
    required this.rpmColor,
    required this.gear,
    required this.rpm,
  });
  final TelemetrySnapshot data;
  final String driverId;
  final Color rpmColor;
  final int gear;
  final int rpm;

  @override
  Widget build(BuildContext context) {
    final rpmFraction = rpm / _kRpmMax;
    final redlineFraction = _kRpmRedline / _kRpmMax;
    final isRedline = rpm >= _kRpmRedline;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TelemetryHeader(label: 'GEAR', driverId: driverId),
        Expanded(
          child: Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: gear.toDouble()),
              duration: const Duration(milliseconds: 120),
              builder: (_, v, _) => Text(
                v.round().toString(),
                style: AppTextStyles.display(color: AppColors.textPrimary)
                    .copyWith(
                      fontSize: 80,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -4,
                    ),
              ),
            ),
          ),
        ),
        // RPM label row
        Row(
          children: [
            Text(
              'RPM',
              style: AppTextStyles.caption(
                color: AppColors.textMuted,
              ).copyWith(fontSize: 9),
            ),
            const Spacer(),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: AppTextStyles.caption(color: rpmColor).copyWith(fontSize: 9, fontWeight: FontWeight.w600),
              child: Text('${rpm}  /  $_kRpmRedline'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        // RPM bar with redline indicator
        TweenAnimationBuilder<double>(
          tween: Tween<double>(end: rpmFraction.clamp(0.0, 1.0)),
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          builder: (_, f, _) => ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 6,
              child: Stack(
                children: [
                  Container(color: AppColors.surface),
                  // Redline zone
                  FractionallySizedBox(
                    widthFactor: 1.0 - redlineFraction,
                    alignment: Alignment.centerRight,
                    child: Container(
                      color: AppColors.red.withValues(alpha: 0.15),
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: f,
                    alignment: Alignment.centerLeft,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      color: rpmColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (isRedline) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              Container(
                width: 5,
                height: 5,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.red,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                'REDLINE',
                style: AppTextStyles.label(
                  color: AppColors.red,
                ).copyWith(fontSize: 9, letterSpacing: 0.8),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
