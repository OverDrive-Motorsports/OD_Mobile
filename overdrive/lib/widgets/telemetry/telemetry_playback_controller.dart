
import 'dart:async';

import 'package:flutter/foundation.dart';

/// Shared playback clock for all telemetry widgets on one page.
class TelemetryPlaybackController extends ChangeNotifier {
    static const Duration _tickInterval = Duration(milliseconds: 50);

    DateTime? _timelineStart;
    Stopwatch? _stopwatch;
    Timer? _timer;

    bool get isPlaying => _stopwatch?.isRunning ?? false;

    /// Absolute timestamp currently displayed by the telemetry widgets.
DateTime? get currentTimestamp {
    final start = _timelineStart;
    final stopwatch = _stopwatch;

    if (start == null || stopwatch == null) {
        return null;
    }

    return start.add(
        const Duration(minutes: 57) + stopwatch.elapsed,
    );
}

Duration get elapsed {
    if (_stopwatch == null) {
        return Duration.zero;
    }

    return const Duration(minutes: 57) + _stopwatch!.elapsed;
}

    /// Starts playback once, using the first available sample timestamp.
    ///
    /// Subsequent widgets and driver changes must not restart the clock.
    void startIfNeeded(DateTime? firstSampleTimestamp) {
        if (_timelineStart != null) {
            return;
        }

        _timelineStart = firstSampleTimestamp ?? DateTime.now();

        _stopwatch = Stopwatch()..start();

        _timer = Timer.periodic(_tickInterval, (_) {
            notifyListeners();
        });

        notifyListeners();
    }

    /// Converts a sample timestamp into the common playback timeline.
    static DateTime? parseTimestamp(Object? value) {
        if (value == null) {
            return null;
        }

        if (value is DateTime) {
            return value;
        }

        return DateTime.tryParse(value.toString());
    }

    /// Returns the sample corresponding to the current playback timestamp.
    ///
    /// The list must be sorted from oldest to newest.
    /// If the cursor is between two samples, the previous sample is used.
    /// If the cursor is outside the data range, the nearest boundary sample
    /// is returned.
    T? sampleAt<T>(
        List<T> samples,
        DateTime? Function(T sample) timestampOf,
    ) {
        if (samples.isEmpty) {
            return null;
        }

        final cursor = currentTimestamp;

        if (cursor == null) {
            return samples.first;
        }

        T selected = samples.first;

        for (final sample in samples) {
            final timestamp = timestampOf(sample);

            if (timestamp == null) {
                continue;
            }

            if (timestamp.isAfter(cursor)) {
                break;
            }

            selected = sample;
        }

        return selected;
    }

    @override
    void dispose() {
        _timer?.cancel();
        _stopwatch?.stop();

        super.dispose();
    }
}
