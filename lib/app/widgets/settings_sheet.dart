import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/settings_controller.dart';
import '../theme/app_theme.dart';

// ══════════════════════════════════════════════════════════════
//  SettingsSheet — GetX bottom sheet
//  Called via Get.bottomSheet(const SettingsSheet())
// ══════════════════════════════════════════════════════════════
class SettingsSheet extends GetView<SettingsController> {
  const SettingsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20, 14, 20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF181828),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [

          // Handle bar
          Center(
            child: Container(
              width: 40, height: 4,
              margin: const EdgeInsets.only(bottom: 18),
              decoration: BoxDecoration(
                color: AppTheme.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Title
          Row(
            children: [
              const Icon(Icons.settings, color: Color(0xFF8AB0E0), size: 18),
              const SizedBox(width: 8),
              Text(
                'Settings',
                style: GoogleFonts.barlowCondensed(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // ── Angle Mode ──
          Obx(() => _SettingRow(
            label:    'Angle Mode',
            subtitle: controller.isDegrees.value ? 'DEGREES' : 'RADIANS',
            value:    controller.isDegrees.value,
            onToggle: controller.toggleDegrees,
          )),

          // ── Vibration ──
          Obx(() => _SettingRow(
            label:    'Vibration',
            value:    controller.vibration.value,
            onToggle: controller.toggleVibration,
          )),

          // ── Sound ──
          Obx(() => _SettingRow(
            label:    'Click Sound',
            value:    controller.sound.value,
            onToggle: controller.toggleSound,
          )),

          const SizedBox(height: 8),

          // ── LCD Contrast ──
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'LCD Contrast',
              style: GoogleFonts.dmSans(
                fontSize: 13,
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Obx(() => Row(
            children: [
              Text('−', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
              Expanded(
                child: Slider(
                  value:     controller.contrast.value,
                  min: 0, max: 100,
                  activeColor:   AppTheme.accent,
                  inactiveColor: AppTheme.border,
                  onChanged:     controller.setContrast,
                ),
              ),
              Text('+', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
            ],
          )),

          const SizedBox(height: 16),

          // ── Close ──
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => Get.back(),
              style: TextButton.styleFrom(
                backgroundColor: AppTheme.surface2,
                foregroundColor: AppTheme.textSecondary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text(
                'Close',
                style: GoogleFonts.barlowCondensed(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Single toggle row ──
class _SettingRow extends StatelessWidget {
  final String    label;
  final String?   subtitle;
  final bool      value;
  final VoidCallback onToggle;

  const _SettingRow({
    required this.label,
    this.subtitle,
    required this.value,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: GoogleFonts.shareTechMono(
                      fontSize: 9,
                      color: AppTheme.textMuted,
                    ),
                  ),
              ],
            ),
          ),

          // Custom animated toggle
          GestureDetector(
            onTap: onToggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 44, height: 24,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: value ? AppTheme.accent : AppTheme.surface2,
                border: Border.all(color: AppTheme.border),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 200),
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.all(3),
                  width: 16, height: 16,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [BoxShadow(
                      color: Color(0x44000000),
                      blurRadius: 3,
                      offset: Offset(0, 1),
                    )],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
