/*
##
## OverDrive 2026
## All Technical rights reserved
##
## [drs_ers.dart] - Telemetry widget showing DRS activation state and ERS charge level with mode-aware colour coding.
##
*/

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/di/telemetry_di.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/championship/driver.dart';
import '../../domain/telemetry/telemetry_engine.dart';
import 'telemetry_item_actions.dart';
import 'telemetry_playback_controller.dart';
import 'telemetry_widget_menu.dart';
import 'telemetry_widget_style.dart';

class DrsErs extends StatefulWidget {
  const DrsErs({
    this.initialDriverId = 'VER',
    this.sessionId,
    this.drivers = const [],
    super.key,
  });

  final String initialDriverId;
  final String? sessionId;
  final List<Driver> drivers;

  @override
  State<DrsErs> createState() => _DrsErsState();
}

class _DrsErsState extends State<DrsErs> {
  late String _driverId;

  final TelemetryDependencyProvider _telemetryProvider =
      TelemetryDependencyProvider();

  List<TelemetryEngine> _samples = [];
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
  void didUpdateWidget(covariant DrsErs oldWidget) {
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

    if (sessionId == null || sessionId.isEmpty || driverNumber == null) {
      setState(() {
        _samples = [];
        _isLoading = false;
        _apiError = driverNumber == null
            ? 'Driver unavailable'
            : 'Session unavailable';
      });
      return;
    }

    setState(() {
      _samples = [];
      _isLoading = true;
      _apiError = null;
    });

    try {
      final telemetry = await _telemetryProvider.getTelemetryEngineUseCase(
        sessionId: sessionId,
        driverNumber: driverNumber,
      );

      if (!mounted || requestId != _loadRequestId) return;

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
        final timeA = a.timestamp ?? DateTime.fromMillisecondsSinceEpoch(0);
        final timeB = b.timestamp ?? DateTime.fromMillisecondsSinceEpoch(0);
        return timeA.compareTo(timeB);
      });

      context.read<TelemetryPlaybackController>().startIfNeeded(
        TelemetryPlaybackController.parseTimestamp(samples.first.timestamp),
      );

      setState(() {
        _samples = samples;
        _isLoading = false;
        _apiError = null;
      });
    } catch (error) {
      if (!mounted || requestId != _loadRequestId) return;

      setState(() {
        _samples = [];
        _isLoading = false;
        _apiError = 'API unavailable';
      });

      debugPrint('[DrsErs] Error loading engine telemetry: $error');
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
      widgetLabel: 'DRS & ERS',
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
    final playback = context.watch<TelemetryPlaybackController>();

    final sample = playback.sampleAt<TelemetryEngine>(
      _samples,
      (sample) => TelemetryPlaybackController.parseTimestamp(sample.timestamp),
    );

    final bool? drsActive = _apiError == null && !_isLoading
        ? sample?.drsActive
        : null;

    final drsColor = drsActive == true
        ? AppColors.green
        : drsActive == false
        ? AppColors.textMuted.withValues(alpha: 0.45)
        : AppColors.textMuted;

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
                  ? _SmallDrs(
                      driverId: _driverId,
                      drsActive: drsActive,
                      drsColor: drsColor,
                      isLoading: _isLoading,
                    )
                  : _LargeDrs(
                      driverId: _driverId,
                      drsActive: drsActive,
                      drsColor: drsColor,
                      isLoading: _isLoading,
                    ),
            );
          },
        ),
      ),
    );
  }
}

class _SmallDrs extends StatelessWidget {
  const _SmallDrs({
    required this.driverId,
    required this.drsActive,
    required this.drsColor,
    required this.isLoading,
  });

  final String driverId;
  final bool? drsActive;
  final Color drsColor;
  final bool isLoading;

  String get _status {
    if (isLoading) return 'LOADING';
    if (drsActive == null) return 'DRS UNAVAILABLE';
    return drsActive! ? 'DRS OPEN' : 'DRS CLOSED';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TelemetryHeader(label: 'DRS / ERS', driverId: driverId),
        const SizedBox(height: 8),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            color: drsColor.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: drsColor.withValues(alpha: 0.50)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: drsColor,
                ),
              ),
              const SizedBox(width: 7),
              Text(
                _status,
                style: AppTextStyles.label(
                  color: drsColor,
                ).copyWith(fontSize: 11, letterSpacing: 0.6),
              ),
            ],
          ),
        ),
        const Spacer(),
        Text(
          'ERS UNAVAILABLE',
          style: AppTextStyles.caption(
            color: AppColors.textMuted,
          ).copyWith(fontSize: 9, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _LargeDrs extends StatelessWidget {
  const _LargeDrs({
    required this.driverId,
    required this.drsActive,
    required this.drsColor,
    required this.isLoading,
  });

  final String driverId;
  final bool? drsActive;
  final Color drsColor;
  final bool isLoading;

  String get _status {
    if (isLoading) return 'LOADING';
    if (drsActive == null) return 'DRS UNAVAILABLE';
    return drsActive! ? 'DRS OPEN' : 'DRS CLOSED';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TelemetryHeader(label: 'DRS / ERS', driverId: driverId),
        const SizedBox(height: 10),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: drsColor.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: drsColor.withValues(alpha: 0.50)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: drsColor,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _status,
                style: AppTextStyles.bodyBold(
                  color: drsColor,
                ).copyWith(fontSize: 15, letterSpacing: 0.5),
              ),
            ],
          ),
        ),
        const Spacer(),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.60),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            'ERS UNAVAILABLE',
            style: AppTextStyles.caption(
              color: AppColors.textMuted,
            ).copyWith(fontSize: 10, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
