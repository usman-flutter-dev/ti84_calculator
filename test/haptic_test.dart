// ══════════════════════════════════════════════════════════════
//  TI-84 Calculator — Platform Channel Tests
//
//  Verifies HapticFeedback actually fires the correct
//  platform method calls, not just that it doesn't throw.
//
//  Run:  flutter test test/haptic_test.dart
// ══════════════════════════════════════════════════════════════

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ti84_calculator/app/controllers/settings_controller.dart';

void main() {
  // Records every method call made on the HapticFeedback platform channel
  final List<MethodCall> hapticLog = [];

  setUp(() {
    hapticLog.clear();
    // Install a mock handler on the platform channel that Flutter's
    // HapticFeedback uses internally (SystemChannels.platform)
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (
          MethodCall call,
        ) async {
          if (call.method == 'HapticFeedback.vibrate') {
            hapticLog.add(call);
          }
          return null;
        });
  });

  tearDown(() {
    // Remove mock so it doesn't bleed into other test files
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
    Get.reset();
  });

  Future<SettingsController> makeSettings({bool vibration = true}) async {
    SharedPreferences.setMockInitialValues({});
    Get.reset();
    final s = SettingsController();
    await s.loadForTest();
    s.vibration.value = vibration;
    return s;
  }

  // ════════════════════════════════════════════
  //  H-01  Light impact fires when vibration on
  // ════════════════════════════════════════════
  test(
    'H-01 haptic() fires HapticFeedback.vibrate with light impact',
    () async {
      final s = await makeSettings(vibration: true);
      s.haptic();
      // Let the platform channel call propagate
      await Future<void>.delayed(Duration.zero);
      expect(hapticLog, isNotEmpty);
      expect(hapticLog.last.method, 'HapticFeedback.vibrate');
      expect(hapticLog.last.arguments, 'HapticFeedbackType.lightImpact');
    },
  );

  // ════════════════════════════════════════════
  //  H-02  Heavy impact fires with heavy=true
  // ════════════════════════════════════════════
  test('H-02 haptic(heavy:true) fires medium impact', () async {
    final s = await makeSettings(vibration: true);
    s.haptic(heavy: true);
    await Future<void>.delayed(Duration.zero);
    expect(hapticLog, isNotEmpty);
    expect(hapticLog.last.arguments, 'HapticFeedbackType.mediumImpact');
  });

  // ════════════════════════════════════════════
  //  H-03  No call when vibration disabled
  // ════════════════════════════════════════════
  test('H-03 haptic() silent when vibration=false', () async {
    final s = await makeSettings(vibration: false);
    s.haptic();
    await Future<void>.delayed(Duration.zero);
    expect(hapticLog, isEmpty);
  });

  // ════════════════════════════════════════════
  //  H-04  Multiple rapid calls all fire
  // ════════════════════════════════════════════
  test('H-04 rapid haptic calls all fire individually', () async {
    final s = await makeSettings(vibration: true);
    s.haptic();
    s.haptic();
    s.haptic();
    await Future<void>.delayed(Duration.zero);
    expect(hapticLog.length, 3);
  });

  // ════════════════════════════════════════════
  //  H-05  Toggle vibration mid-session
  // ════════════════════════════════════════════
  test('H-05 toggling vibration off stops haptic mid-session', () async {
    final s = await makeSettings(vibration: true);
    s.haptic(); // fires
    s.toggleVibration(); // turn off
    s.haptic(); // should NOT fire
    await Future<void>.delayed(Duration.zero);
    expect(hapticLog.length, 1); // only the first one
  });
}
