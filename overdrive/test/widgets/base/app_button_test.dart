/*
 ##
 ## OverDrive 2026
 ## All Technical rights reserved
 ##
 ## app_button_test.dart - Widget tests for AppButton.
 ##
 */

// ignore_for_file: depend_on_referenced_packages

import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:overdrive/widgets/base/app_button.dart';

import '../../helpers/test_app.dart';

void main() {
  group('AppButton', () {
    testWidgets('calls the callback when enabled', (WidgetTester tester) async {
      var tapCount = 0;

      await pumpTestApp(
        tester,
        Scaffold(
          body: Center(
            child: AppButton(label: 'Save', onPressed: () => tapCount++),
          ),
        ),
      );

      await tester.tap(find.text('Save'));
      await tester.pump();

      expect(tapCount, 1);
    });

    testWidgets('ignores taps and shows progress when loading', (
      WidgetTester tester,
    ) async {
      var tapCount = 0;

      await pumpTestApp(
        tester,
        Scaffold(
          body: Center(
            child: AppButton(
              label: 'Save',
              isLoading: true,
              onPressed: () => tapCount++,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Save'));
      await tester.pump();

      expect(tapCount, 0);
      expect(find.byType(CupertinoActivityIndicator), findsOneWidget);
    });

    testWidgets('renders a leading icon and fills the available width', (
      WidgetTester tester,
    ) async {
      var tapped = false;

      await pumpTestApp(
        tester,
        Scaffold(
          body: AppButton(
            label: 'Monaco 2026',
            icon: Icons.play_arrow_rounded,
            fullWidth: true,
            onPressed: () => tapped = true,
          ),
        ),
      );

      await tester.tap(find.text('Monaco 2026'));
      await tester.pump();

      expect(tapped, isTrue);
      expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
    });

    testWidgets('glass style blurs what is behind it', (
      WidgetTester tester,
    ) async {
      const stripe = 8.0;
      final boundaryKey = GlobalKey();

      await pumpTestApp(
        tester,
        Center(
          child: RepaintBoundary(
            key: boundaryKey,
            child: SizedBox(
              width: 320,
              height: 80,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Row(
                    children: [
                      for (var i = 0; i < 40; i++)
                        Container(
                          width: stripe,
                          color: i.isEven ? Colors.white : Colors.black,
                        ),
                    ],
                  ),
                  AppButton(
                    label: 'TV',
                    style: AppButtonStyle.glass,
                    fullWidth: true,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      final boundary =
          boundaryKey.currentContext!.findRenderObject()!
              as RenderRepaintBoundary;
      final reds = <int>[];
      await tester.runAsync(() async {
        final image = await boundary.toImage();
        final bytes = (await image.toByteData())!;
        for (var x = 40; x < 100; x++) {
          reds.add(bytes.getUint8((40 * image.width + x) * 4));
        }
        image.dispose();
      });

      final contrast = reds.reduce(math.max) - reds.reduce(math.min);
      expect(contrast, lessThan(20));
    });
  });
}
