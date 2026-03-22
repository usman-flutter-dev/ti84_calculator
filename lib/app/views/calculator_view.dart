import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/calculator_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/lcd_display.dart';
import '../widgets/calculator_keypad.dart';
import '../widgets/settings_sheet.dart';

// ══════════════════════════════════════════════════════════════
//  CalculatorView — Root screen
//
//  Layout:
//   ┌─────────────────────────────┐
//   │  AppBar (brand + settings)  │
//   │  LCD Display                │
//   │  F-key row (Y= WIN ZOOM...) │
//   │  Keypad (all keys)          │
//   └─────────────────────────────┘
// ══════════════════════════════════════════════════════════════

class CalculatorView extends GetView<CalculatorController> {
  const CalculatorView({super.key});

  @override
  Widget build(BuildContext context) {
    // Physical keyboard support
    return KeyboardListener(
      focusNode: FocusNode()..requestFocus(),
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: Scaffold(
        backgroundColor: AppTheme.bg,
        body: SafeArea(
          child: Column(
            children: [
              _Header(),
              // LCD display — fixed height
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 1),
                child: SizedBox(height: 170, child: const LcdDisplay()),
              ),
              // F-key row
              _FKeyRow(),
              // Divider
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Container(
                  height: 2,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        AppTheme.border,
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),

              // Keypad — fills remaining space
              const Expanded(child: CalculatorKeypad()),
            ],
          ),
        ),
      ),
    );
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return;
    final key = event.logicalKey;

    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      controller.pressEnter();
    } else if (key == LogicalKeyboardKey.backspace) {
      controller.backspace();
    } else if (key == LogicalKeyboardKey.escape ||
        key == LogicalKeyboardKey.delete) {
      controller.pressClear();
    } else if (key == LogicalKeyboardKey.arrowLeft) {
      controller.cursorLeft();
    } else if (key == LogicalKeyboardKey.arrowRight) {
      controller.cursorRight();
    } else if (key == LogicalKeyboardKey.arrowUp) {
      // history up — called via toggle2nd then histDown trick
    } else {
      // Printable characters
      final char = event.character;
      if (char != null && char.isNotEmpty) {
        if (RegExp(r'^[0-9+\-*/.^%(),eE]$').hasMatch(char)) {
          controller.insertChar(char);
        }
      }
    }
  }
}

// ── Header bar ──
class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
      child: Row(
        children: [
          // Blue accent bar (TI-84 left stripe)
          Container(
            width: 4,
            height: 36,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF3A88EA), Color(0xFF1852B0)],
              ),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Texas Instruments',
                style: GoogleFonts.barlowCondensed(
                  fontSize: 9,
                  color: AppTheme.textMuted,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
              Text(
                'TI84 Calculator',
                style: GoogleFonts.barlowCondensed(
                  fontSize: 18,
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
          const Spacer(),
          // Settings button
          GestureDetector(
            onTap: () => Get.bottomSheet(
              const SettingsSheet(),
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
            ),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppTheme.surface2,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.border),
              ),
              child: const Icon(
                Icons.settings_outlined,
                color: Color(0xFF8AB0E0),
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── F-key row (Y=, WIN, ZOOM, TRACE, GRAPH) ──
class _FKeyRow extends StatelessWidget {
  final _keys = const [
    ('statplot', 'y='),
    ('tblset', 'window'),
    ('format', 'zoom'),
    ('calc', 'trace'),
    ('table', 'graph'),
  ];

  const _FKeyRow();

  @override
  Widget build(BuildContext context) {
    final c = Get.find<CalculatorController>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
      child: Row(
        children: _keys.map((k) {
          return Expanded(
            child: GestureDetector(
              onTap: () => c.pressFeature(k.$2.toUpperCase()),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                padding: const EdgeInsets.symmetric(vertical: 5),
                decoration: const BoxDecoration(
                  color: Color(0xFF1A1A28),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(4),
                    topRight: Radius.circular(4),
                    bottomLeft: Radius.circular(4),
                    bottomRight: Radius.circular(4),
                  ),
                  border: Border(
                    top: BorderSide(color: Color(0xFF2A2A3A)),
                    left: BorderSide(color: Color(0xFF2A2A3A)),
                    right: BorderSide(color: Color(0xFF2A2A3A)),
                    bottom: BorderSide(color: Color(0xFF2A2A3A)),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      k.$1,
                      style: GoogleFonts.barlowCondensed(
                        fontSize: 7,
                        color: AppTheme.accent,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                    ),
                    Text(
                      k.$2,
                      style: GoogleFonts.barlowCondensed(
                        fontSize: 11,
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
