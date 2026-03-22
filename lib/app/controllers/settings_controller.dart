import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Handles all user settings with persistence.
class SettingsController extends GetxController {
  // ── Reactive state ──
  final isDegrees = true.obs;
  final vibration = true.obs;
  final sound = true.obs;
  final contrast = 50.0.obs; // 0–100 → maps to LCD brightness

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    isDegrees.value = p.getBool('isDegrees') ?? true;
    vibration.value = p.getBool('vibration') ?? true;
    sound.value = p.getBool('sound') ?? true;
    contrast.value = p.getDouble('contrast') ?? 50.0;
  }

  /// Exposed for testing only — awaits the full async _load()
  Future<void> loadForTest() => _load();

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('isDegrees', isDegrees.value);
    await p.setBool('vibration', vibration.value);
    await p.setBool('sound', sound.value);
    await p.setDouble('contrast', contrast.value);
  }

  void toggleDegrees() {
    isDegrees.value = !isDegrees.value;
    _save();
  }

  void toggleVibration() {
    vibration.value = !vibration.value;
    _save();
  }

  void toggleSound() {
    sound.value = !sound.value;
    _save();
  }

  // BEFORE (broken — only updates in memory):
  void setContrast(double v) {
    contrast.value = v;
    _save();
  }

  /// Call this from any key press
  void haptic({bool heavy = false}) {
    if (!vibration.value) return;
    if (heavy) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.lightImpact();
    }
  }

  /// LCD background color derived from contrast slider
  /// contrast=0 → dark/dim  contrast=100 → bright green-yellow
  double get lcdLightness => 0.55 + (contrast.value / 100) * 0.25;
}
