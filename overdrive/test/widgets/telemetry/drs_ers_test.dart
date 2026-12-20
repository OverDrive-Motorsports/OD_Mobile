/*
 ##
 ## OverDrive 2026
 ## All Technical rights reserved
 ##
 ## drs_ers_test.dart - Widget tests for DrsErs.
 ##
 */

// ignore_for_file: depend_on_referenced_packages

import 'package:flutter_test/flutter_test.dart';
import 'package:overdrive/widgets/telemetry/drs_ers.dart';

import '../../helpers/test_app.dart';

void main() {
  group('DrsErs', () {
    testWidgets('renders the large layout with unavailable telemetry states', (
      WidgetTester tester,
    ) async {
      await pumpTelemetryTestApp(tester, const DrsErs());

      expect(find.text('DRS / ERS'), findsOneWidget);
      expect(find.text('VER'), findsOneWidget);
      expect(find.text('ERS UNAVAILABLE'), findsOneWidget);
      expect(find.text('DRS UNAVAILABLE'), findsOneWidget);
    });

    testWidgets('renders the small layout with its known overflow', (
      WidgetTester tester,
    ) async {
      await pumpTelemetryTestApp(
        tester,
        const DrsErs(initialDriverId: 'VER'),
        width: 150,
        height: 150,
      );

      expect(find.text('DRS / ERS'), findsOneWidget);
      expect(find.text('VER'), findsOneWidget);
      expect(tester.takeException(), isNotNull);
    });

    testWidgets('tapping the widget opens the driver-switcher menu', (
      WidgetTester tester,
    ) async {
      await pumpTelemetryTestApp(tester, const DrsErs());

      await tester.tap(find.byType(DrsErs));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('DRS & ERS'), findsOneWidget);
      expect(find.text('DRIVER'), findsOneWidget);
    });
  });
}
