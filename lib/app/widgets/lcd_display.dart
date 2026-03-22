import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/calculator_controller.dart';
import '../controllers/settings_controller.dart';
import '../theme/app_theme.dart';

// ══════════════════════════════════════════════════════════════
//  LcdDisplay
//  The green screen at the top of the calculator.
//  Shows: status bar, history, current expression, result.
// ══════════════════════════════════════════════════════════════
class LcdDisplay extends StatefulWidget {
  const LcdDisplay({super.key});

  @override
  State<LcdDisplay> createState() => _LcdDisplayState();
}

class _LcdDisplayState extends State<LcdDisplay>
    with SingleTickerProviderStateMixin {
  // final _calc     = Get.find<CalculatorController>();
  final _settings = Get.find<SettingsController>();

  // Blinking cursor animation
  late AnimationController _blinkCtrl;
  late Animation<double> _blinkAnim;

  @override
  void initState() {
    super.initState();
    _blinkCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _blinkAnim = Tween(begin: 1.0, end: 0.0).animate(_blinkCtrl);
  }

  @override
  void dispose() {
    _blinkCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // LCD brightness driven by contrast setting
      final lcdColor = HSLColor.fromColor(
        AppTheme.lcdBg,
      ).withLightness(_settings.lcdLightness).toColor();

      return Container(
        decoration: BoxDecoration(
          color: lcdColor,
          borderRadius: BorderRadius.circular(10),
          boxShadow: const [
            BoxShadow(
              color: Color(0x44000000),
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Scanline + glare overlay
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: 0.07),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _StatusBar(),
                  const SizedBox(height: 4),
                  Expanded(child: _HistoryList()),
                  const SizedBox(height: 4),
                  _InputArea(blinkAnim: _blinkAnim),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}

// ── Status bar: NORMAL FLOAT AUTO | DEG/RAD | 2nd | A ──
class _StatusBar extends StatelessWidget {
  final _calc = Get.find<CalculatorController>();
  final _settings = Get.find<SettingsController>();

  _StatusBar();

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Row(
        children: [
          _badge('NORMAL'),
          const SizedBox(width: 3),
          _badge('FLOAT'),
          const SizedBox(width: 3),
          _badge('AUTO'),
          const SizedBox(width: 6),
          _modeText('2nd', _calc.is2nd.value),
          const SizedBox(width: 4),
          _modeText('A', _calc.isAlpha.value),
          const Spacer(),
          _badge('REAL'),
          const SizedBox(width: 3),
          _badge(_settings.isDegrees.value ? 'DEG' : 'RAD'),
        ],
      ),
    );
  }

  Widget _badge(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
    decoration: BoxDecoration(
      color: AppTheme.lcdText.withValues(alpha: 0.18),
      borderRadius: BorderRadius.circular(2),
    ),
    child: Text(
      text,
      style: GoogleFonts.shareTechMono(
        fontSize: 7,
        color: AppTheme.lcdText,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  Widget _modeText(String text, bool active) => Text(
    text,
    style: GoogleFonts.shareTechMono(
      fontSize: 8,
      fontWeight: FontWeight.w700,
      color: active ? AppTheme.lcdText : AppTheme.lcdDim.withValues(alpha: 0.5),
    ),
  );
}

// ── History: last 4 calculations ──
class _HistoryList extends StatelessWidget {
  final _calc = Get.find<CalculatorController>();

  _HistoryList();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final hist = _calc.history;
      if (hist.isEmpty) return const SizedBox.shrink();

      return Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: hist
            .map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 1.5),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.expr,
                        style: GoogleFonts.shareTechMono(
                          fontSize: 10,
                          color: AppTheme.lcdMuted,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      item.result,
                      style: GoogleFonts.shareTechMono(
                        fontSize: 10.5,
                        color: AppTheme.lcdText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      );
    });
  }
}

// ── Input area: expression + blinking cursor + result ──
class _InputArea extends StatelessWidget {
  final Animation<double> blinkAnim;

  final _calc = Get.find<CalculatorController>();

  _InputArea({required this.blinkAnim});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: AppTheme.lcdText.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
      ),
      padding: const EdgeInsets.only(top: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // ── Expression with blinking cursor ──
          Obx(() {
            final expr = _calc.expression.value;
            return AnimatedBuilder(
              animation: blinkAnim,
              builder: (_, _) => RichText(
                textAlign: TextAlign.right,
                text: TextSpan(
                  style: GoogleFonts.shareTechMono(
                    fontSize: 15,
                    color: AppTheme.lcdText,
                  ),
                  children: [
                    TextSpan(text: expr),
                    WidgetSpan(
                      child: Opacity(
                        opacity: blinkAnim.value,
                        child: Container(
                          width: 8,
                          height: 14,
                          margin: const EdgeInsets.only(left: 1),
                          decoration: BoxDecoration(
                            color: AppTheme.lcdText,
                            borderRadius: BorderRadius.circular(1),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: 3),

          // ── Result or live preview ──
          Obx(() {
            final res = _calc.result.value;
            final preview = _calc.livePreview.value;
            final errMsg = _calc.errorMsg.value;
            final isErr = _calc.isError.value;

            if (errMsg.isNotEmpty) {
              return Text(
                errMsg,
                style: GoogleFonts.shareTechMono(
                  fontSize: 10,
                  color: isErr ? const Color(0xFF8B0000) : AppTheme.lcdMuted,
                  fontWeight: FontWeight.w700,
                ),
              );
            }

            if (res.isNotEmpty) {
              return Text(
                res,
                style: GoogleFonts.shareTechMono(
                  fontSize: 22,
                  color: AppTheme.lcdText,
                  fontWeight: FontWeight.w700,
                ),
              );
            }

            if (preview.isNotEmpty) {
              return Text(
                preview,
                style: GoogleFonts.shareTechMono(
                  fontSize: 18,
                  color: AppTheme.lcdText.withValues(alpha: 0.38),
                  fontWeight: FontWeight.w700,
                ),
              );
            }

            return const SizedBox(height: 24);
          }),
        ],
      ),
    );
  }
}
