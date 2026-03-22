// ══════════════════════════════════════════════════════════════
//  TI-84 Calculator — Performance Tests
//
//  Covers:
//   P-01  App launch time threshold
//   P-02  AnimationController memory leak detection
//   P-03  Controller disposal
//   P-04  Evaluation speed
//
//  Run:  flutter test test/performance_test.dart
// ══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ti84_calculator/app/bindings/app_binding.dart';
import 'package:ti84_calculator/app/controllers/calculator_controller.dart';
import 'package:ti84_calculator/app/controllers/settings_controller.dart';
import 'package:ti84_calculator/app/theme/app_theme.dart';
import 'package:ti84_calculator/app/views/calculator_view.dart';
import 'package:ti84_calculator/app/widgets/lcd_display.dart';

// ─────────────────────────────────────────────
//  Helpers
// ─────────────────────────────────────────────
Future<CalculatorController> _boot() async {
  SharedPreferences.setMockInitialValues({});
  Get.reset();
  final s = SettingsController();
  Get.put<SettingsController>(s, permanent: true);
  await s.loadForTest();
  final c = CalculatorController();
  Get.put<CalculatorController>(c, permanent: true);
  return c;
}

void main() {
  tearDown(() => Get.reset());

  // ════════════════════════════════════════════
  //  P-01  App Launch Time
  // ════════════════════════════════════════════
  group('P-01 App Launch Time', () {
    testWidgets('App first frame renders within 2 seconds', (tester) async {
      SharedPreferences.setMockInitialValues({});
      Get.reset();
      final s = SettingsController();
      Get.put<SettingsController>(s, permanent: true);
      await s.loadForTest();

      final stopwatch = Stopwatch()..start();

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.dark,
          initialBinding: AppBinding(),
          home: const CalculatorView(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      stopwatch.stop();

      expect(
        stopwatch.elapsedMilliseconds,
        lessThan(2000),
        reason:
            'First frame took ${stopwatch.elapsedMilliseconds}ms — '
            'expected under 2000ms',
      );
    });

    testWidgets('Controllers initialise within 500ms', (tester) async {
      final stopwatch = Stopwatch()..start();
      await _boot();
      stopwatch.stop();
      expect(
        stopwatch.elapsedMilliseconds,
        lessThan(500),
        reason: 'Controller boot took ${stopwatch.elapsedMilliseconds}ms',
      );
    });

    testWidgets('SharedPreferences load completes within 200ms', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        'isDegrees': false,
        'contrast': 75.0,
        'vibration': false,
      });
      Get.reset();
      final s = SettingsController();
      final stopwatch = Stopwatch()..start();
      await s.loadForTest();
      stopwatch.stop();
      expect(
        stopwatch.elapsedMilliseconds,
        lessThan(200),
        reason: 'Prefs load took ${stopwatch.elapsedMilliseconds}ms',
      );
    });
  });

  // ════════════════════════════════════════════
  //  P-02  AnimationController Memory Leak
  // ════════════════════════════════════════════
  group('P-02 AnimationController Leak Detection', () {
    testWidgets(
      'LcdDisplay disposes AnimationController when removed from tree',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        Get.reset();
        final s = SettingsController();
        Get.put<SettingsController>(s, permanent: true);
        await s.loadForTest();
        Get.put<CalculatorController>(CalculatorController(), permanent: true);

        // Mount LcdDisplay
        await tester.pumpWidget(
          GetMaterialApp(
            theme: AppTheme.dark,
            home: const Scaffold(body: LcdDisplay()),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));

        // Unmount LcdDisplay by replacing it with an empty widget
        await tester.pumpWidget(
          const GetMaterialApp(home: Scaffold(body: SizedBox.shrink())),
        );
        await tester.pump(const Duration(milliseconds: 100));

        // If AnimationController was not disposed, Flutter throws
        // "A Ticker was disposed with an active TickerProvider".
        // takeException() returning null means it was disposed cleanly.
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('Rebuilding LcdDisplay multiple times does not leak tickers', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      Get.reset();
      final s = SettingsController();
      Get.put<SettingsController>(s, permanent: true);
      await s.loadForTest();
      Get.put<CalculatorController>(CalculatorController(), permanent: true);

      // Mount and unmount the full app 3 times
      for (int i = 0; i < 3; i++) {
        await tester.pumpWidget(
          GetMaterialApp(
            theme: AppTheme.dark,
            initialBinding: AppBinding(),
            home: const CalculatorView(),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));

        await tester.pumpWidget(
          const GetMaterialApp(home: Scaffold(body: SizedBox.shrink())),
        );
        await tester.pump(const Duration(milliseconds: 100));

        expect(
          tester.takeException(),
          isNull,
          reason: 'Ticker leak detected on mount/unmount cycle $i',
        );
      }
    });
  });

  // ════════════════════════════════════════════
  //  P-03  Controller Disposal
  // ════════════════════════════════════════════
  group('P-03 Controller Disposal', () {
    test('Get.reset() clears all registered controllers', () async {
      await _boot();
      expect(Get.isRegistered<CalculatorController>(), isTrue);
      expect(Get.isRegistered<SettingsController>(), isTrue);
      Get.reset();
      expect(Get.isRegistered<CalculatorController>(), isFalse);
      expect(Get.isRegistered<SettingsController>(), isFalse);
    });

    test('Re-booting after Get.reset() works cleanly', () async {
      final c1 = await _boot();
      c1.insert('42');
      Get.reset();
      // Boot a fresh instance — old state must not bleed through
      final c2 = await _boot();
      expect(c2.expression.value, isEmpty);
    });

    test('CalculatorController state is clean after boot', () async {
      final c = await _boot();
      expect(c.expression.value, isEmpty);
      expect(c.result.value, isEmpty);
      expect(c.isError.value, isFalse);
      expect(c.is2nd.value, isFalse);
      expect(c.isAlpha.value, isFalse);
      expect(c.history.isEmpty, isTrue);
    });
  });

  // ════════════════════════════════════════════
  //  P-04  Evaluation Speed
  // ════════════════════════════════════════════
  group('P-04 Evaluation Speed', () {
    test('Simple arithmetic evaluates within 50ms', () async {
      final c = await _boot();
      final sw = Stopwatch()..start();
      c.insert('12345+67890');
      c.pressEnter();
      sw.stop();
      expect(
        sw.elapsedMilliseconds,
        lessThan(50),
        reason: 'Simple eval took ${sw.elapsedMilliseconds}ms',
      );
    });

    test('Trig function evaluates within 100ms', () async {
      final c = await _boot();
      Get.find<SettingsController>().isDegrees.value = true;
      final sw = Stopwatch()..start();
      c.insert('sin(45)');
      c.pressEnter();
      sw.stop();
      expect(
        sw.elapsedMilliseconds,
        lessThan(100),
        reason: 'Trig eval took ${sw.elapsedMilliseconds}ms',
      );
    });

    test('100 sequential evaluations complete within 1 second', () async {
      final c = await _boot();
      final sw = Stopwatch()..start();
      for (int i = 0; i < 100; i++) {
        c.insert('$i*$i');
        c.pressEnter();
        c.pressClear();
      }
      sw.stop();
      expect(
        sw.elapsedMilliseconds,
        lessThan(1000),
        reason: '100 evals took ${sw.elapsedMilliseconds}ms',
      );
    });

    test('Complex nested expression evaluates within 200ms', () async {
      final c = await _boot();
      final sw = Stopwatch()..start();
      c.insert('sin(cos(tan(√(2^10+3^5))))');
      c.pressEnter();
      sw.stop();
      expect(
        sw.elapsedMilliseconds,
        lessThan(200),
        reason: 'Complex eval took ${sw.elapsedMilliseconds}ms',
      );
    });
  });
}
