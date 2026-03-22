// ══════════════════════════════════════════════════════════════
//  TI-84 Calculator — Edge Case Tests
//
//  Covers:
//   E-01  Very long result overflow
//   E-02  Rapid key tapping stress test
//   E-03  Landscape layout
//   E-04  Font scaling / accessibility
//
//  Run:  flutter test test/edge_case_test.dart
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

Future<void> _pumpApp(WidgetTester tester, {Size? size}) async {
  if (size != null) {
    await tester.binding.setSurfaceSize(size);
  }
  SharedPreferences.setMockInitialValues({});
  Get.reset();
  final s = SettingsController();
  Get.put<SettingsController>(s, permanent: true);
  await s.loadForTest();
  await tester.pumpWidget(
    GetMaterialApp(
      theme: AppTheme.dark,
      initialBinding: AppBinding(),
      home: const CalculatorView(),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  tearDown(() async {
    Get.reset();
    // Reset surface size after each test
    await TestWidgetsFlutterBinding.ensureInitialized().setSurfaceSize(null);
  });

  // ════════════════════════════════════════════
  //  E-01  Very Long Results
  // ════════════════════════════════════════════
  group('E-01 Long Result Overflow', () {
    test('Result with 10+ digits does not crash', () async {
      final c = await _boot();
      c.insert('99999999*99999999');
      c.pressEnter();
      // Should either show E-notation or a valid result, never throw
      expect(c.result.value.isNotEmpty || c.isError.value, isTrue);
    });

    test('Very long expression string does not crash', () async {
      final c = await _boot();
      // 200-character expression
      final expr = '1+' * 99 + '1';
      c.insert(expr);
      c.pressEnter();
      expect(c.result.value.isNotEmpty || c.isError.value, isTrue);
    });

    testWidgets('Long result renders without overflow exception', (
      tester,
    ) async {
      await _pumpApp(tester);
      final c = Get.find<CalculatorController>();
      c.insert('99999999*99999999');
      c.pressEnter();
      await tester.pump(const Duration(milliseconds: 100));
      // No RenderFlex overflow should be thrown
      expect(tester.takeException(), isNull);
    });

    testWidgets('Long expression string renders without overflow exception', (
      tester,
    ) async {
      await _pumpApp(tester);
      final c = Get.find<CalculatorController>();
      // Type a very long expression via the controller
      c.insert('123456789+987654321+111111111+222222222+333333333');
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
    });

    testWidgets('LCD display clips long content without throwing', (
      tester,
    ) async {
      await _pumpApp(tester);
      final c = Get.find<CalculatorController>();
      c.insert('sin(cos(tan(log(ln(√(99999999+99999999))))))');
      await tester.pump(const Duration(milliseconds: 100));
      // LcdDisplay must still be present — not replaced by an error widget
      expect(find.byType(LcdDisplay), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  // ════════════════════════════════════════════
  //  E-02  Rapid Key Tapping Stress Test
  // ════════════════════════════════════════════
  group('E-02 Rapid Key Tapping', () {
    test('100 rapid insertChar calls do not crash', () async {
      final c = await _boot();
      for (int i = 0; i < 100; i++) {
        c.insertChar('${i % 10}');
      }
      expect(c.expression.value.length, 100);
    });

    test('50 rapid evaluations do not crash', () async {
      final c = await _boot();
      for (int i = 0; i < 50; i++) {
        c.insert('$i+$i');
        c.pressEnter();
        c.pressClear();
      }
      // Last result should be 49+49 = 98
      expect(c.history.isNotEmpty, isTrue);
    });

    test('Alternating insert/backspace 50 times stays consistent', () async {
      final c = await _boot();
      for (int i = 0; i < 50; i++) {
        c.insertChar('5');
        c.backspace();
      }
      expect(c.expression.value, isEmpty);
    });

    test('Rapid toggle2nd 100 times ends in correct state', () async {
      final c = await _boot();
      for (int i = 0; i < 100; i++) {
        c.toggle2nd();
      }
      // 100 toggles = even number → back to false
      expect(c.is2nd.value, isFalse);
    });

    testWidgets('50 rapid button taps do not crash UI', (tester) async {
      await _pumpApp(tester);
      for (int i = 0; i < 50; i++) {
        await tester.tap(find.text('${i % 10}').first);
        await tester.pump();
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('Rapid enter taps do not crash UI', (tester) async {
      await _pumpApp(tester);
      final c = Get.find<CalculatorController>();
      c.insert('5+5');
      for (int i = 0; i < 20; i++) {
        await tester.tap(find.text('enter').first);
        await tester.pump();
      }
      expect(tester.takeException(), isNull);
    });
  });

  // ════════════════════════════════════════════
  //  E-03  Landscape Layout
  // ════════════════════════════════════════════
  group('E-03 Landscape Layout', () {
    testWidgets('App renders in landscape without overflow', (tester) async {
      // Standard landscape phone dimensions
      await _pumpApp(tester, size: const Size(812, 375));
      expect(tester.takeException(), isNull);
      expect(find.byType(CalculatorView), findsOneWidget);
    });

    testWidgets('LCD display visible in landscape', (tester) async {
      await _pumpApp(tester, size: const Size(812, 375));
      expect(find.byType(LcdDisplay), findsOneWidget);
    });

    testWidgets('Key buttons still tappable in landscape', (tester) async {
      await _pumpApp(tester, size: const Size(812, 375));
      await tester.tap(find.text('5').first);
      await tester.pump();
      final c = Get.find<CalculatorController>();
      expect(c.expression.value, contains('5'));
    });

    testWidgets('Calculation works correctly in landscape', (tester) async {
      await _pumpApp(tester, size: const Size(812, 375));
      final c = Get.find<CalculatorController>();
      c.insert('6*7');
      c.pressEnter();
      await tester.pump(const Duration(milliseconds: 100));
      expect(c.result.value, '42');
    });

    testWidgets('Narrow landscape (667×375) no overflow exception', (
      tester,
    ) async {
      await _pumpApp(tester, size: const Size(667, 375));
      expect(tester.takeException(), isNull);
    });
  });

  // ════════════════════════════════════════════
  //  E-04  Font Scaling / Accessibility
  // ════════════════════════════════════════════
  group('E-04 Font Scaling', () {
    /// Pumps the app with a custom textScaleFactor to simulate
    /// the user having increased their system font size.
    Future<void> pumpWithScale(WidgetTester tester, double scale) async {
      SharedPreferences.setMockInitialValues({});
      Get.reset();
      final s = SettingsController();
      Get.put<SettingsController>(s, permanent: true);
      await s.loadForTest();
      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.dark,
          initialBinding: AppBinding(),
          builder: (context, child) => MediaQuery(
            // Override textScaler for the entire app
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: const CalculatorView(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }

    testWidgets('textScale 1.0 (default) — no overflow', (tester) async {
      await pumpWithScale(tester, 1.0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('textScale 1.5 (large text) — no overflow', (tester) async {
      await pumpWithScale(tester, 1.5);
      expect(tester.takeException(), isNull);
    });

    testWidgets('textScale 2.0 (extra large) — no overflow', (tester) async {
      await pumpWithScale(tester, 2.0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('textScale 0.8 (small text) — no overflow', (tester) async {
      await pumpWithScale(tester, 0.8);
      expect(tester.takeException(), isNull);
    });

    testWidgets('textScale 3.0 (maximum accessibility) — no crash', (
      tester,
    ) async {
      await pumpWithScale(tester, 3.0);
      // At extreme scale the layout may clip but must never throw
      expect(tester.takeException(), isNull);
    });

    testWidgets('Key labels still findable at textScale 1.5', (tester) async {
      await pumpWithScale(tester, 1.5);
      expect(find.text('enter'), findsOneWidget);
      expect(find.text('clear'), findsOneWidget);
    });

    testWidgets('Calculation still works at textScale 2.0', (tester) async {
      await pumpWithScale(tester, 2.0);
      final c = Get.find<CalculatorController>();
      c.insert('3+3');
      c.pressEnter();
      await tester.pump(const Duration(milliseconds: 100));
      expect(c.result.value, '6');
    });
  });
}
