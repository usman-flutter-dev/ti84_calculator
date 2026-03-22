import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ══════════════════════════════════════════════════════════════
//  CalcKey — Reusable calculator button
//
//  Every key on the calculator uses this widget.
//  Supports:
//   - Main label (center, large)
//   - Top label (2nd function, small cyan)
//   - Alpha label (top-right, small green)
//   - Multiple color themes
//   - Press animation (scale + brightness)
// ══════════════════════════════════════════════════════════════
class CalcKey extends StatefulWidget {
  final String label; // Main key label
  final String? topLabel; // 2nd function label (cyan, top-center)
  final String? alphaLabel; // Alpha label (green, top-right)
  final VoidCallback? onTap;
  final KeyTheme theme;
  final double? fontSize; // Override main label size
  final bool wide; // Span 2 columns

  const CalcKey({
    super.key,
    required this.label,
    this.topLabel,
    this.alphaLabel,
    this.onTap,
    this.theme = KeyTheme.dark,
    this.fontSize,
    this.wide = false,
  });

  @override
  State<CalcKey> createState() => _CalcKeyState();
}

class _CalcKeyState extends State<CalcKey> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 60),
      reverseDuration: const Duration(milliseconds: 120),
    );
    _scale = Tween(
      begin: 1.0,
      end: 0.88,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _onTapDown(_) {
    _ctrl.forward();
  }

  void _onTapUp(_) {
    _ctrl.reverse();
    widget.onTap?.call();
  }

  void _onTapCancel() {
    _ctrl.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final colors = _keyColors(widget.theme);

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: AnimatedBuilder(
        animation: _scale,
        builder: (_, child) =>
            Transform.scale(scale: _scale.value, child: child),
        child: Container(
          constraints: const BoxConstraints(minHeight: 42),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [colors.top, colors.bottom],
            ),
            borderRadius: BorderRadius.circular(7),
            boxShadow: [
              BoxShadow(
                color: colors.shadow,
                offset: const Offset(0, 4),
                blurRadius: 2,
              ),
            ],
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.06),
              width: 0.5,
            ),
          ),
          child: Stack(
            children: [
              // Top highlight line
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 1,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(7),
                    ),
                  ),
                ),
              ),

              // 2nd / top label — top center
              if (widget.topLabel != null)
                Positioned(
                  top: 3,
                  left: 0,
                  right: 0,
                  child: Text(
                    widget.topLabel!,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.barlowCondensed(
                      fontSize: 7,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF72C4FF),
                      letterSpacing: 0.3,
                    ),
                  ),
                ),

              // Alpha label — top right
              if (widget.alphaLabel != null)
                Positioned(
                  top: 3,
                  right: 4,
                  child: Text(
                    widget.alphaLabel!,
                    style: GoogleFonts.barlowCondensed(
                      fontSize: 7,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF7AFA7A),
                    ),
                  ),
                ),

              // Main label — centered
              Center(
                child: Padding(
                  padding: EdgeInsets.only(
                    top: (widget.topLabel != null || widget.alphaLabel != null)
                        ? 8
                        : 0,
                  ),
                  child: Text(
                    widget.label,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.barlowCondensed(
                      fontSize:
                          widget.fontSize ?? _defaultFontSize(widget.label),
                      fontWeight: FontWeight.w700,
                      color: colors.text,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  double _defaultFontSize(String label) {
    if (label.length == 1) return 20;
    if (label.length == 2) return 16;
    if (label.length <= 4) return 13;
    return 11;
  }
}

// ── Key color themes ──
enum KeyTheme { dark, blue, green, gray, white, orange, red, enter }

class _KeyColors {
  final Color top, bottom, shadow, text;
  const _KeyColors({
    required this.top,
    required this.bottom,
    required this.shadow,
    required this.text,
  });
}

_KeyColors _keyColors(KeyTheme t) {
  switch (t) {
    case KeyTheme.dark:
      return const _KeyColors(
        top: Color(0xFF3C3C3C),
        bottom: Color(0xFF242424),
        // shadow: Color(0xFF090909),
        shadow: Colors.white10,
        text: Color(0xFFFFFFFF),
      );
    case KeyTheme.blue:
      return const _KeyColors(
        top: Color(0xFF2E80DC),
        bottom: Color(0xFF1852AC),
        shadow: Color(0xFF082A6A),
        text: Color(0xFFD0EEFF),
      );
    case KeyTheme.green:
      return const _KeyColors(
        top: Color(0xFF38AC38),
        bottom: Color(0xFF208A20),
        shadow: Color(0xFF0E5A0E),
        text: Color(0xFFFFFFFF),
      );
    case KeyTheme.gray:
      return const _KeyColors(
        top: Color(0xFF7E7E7E),
        bottom: Color(0xFF5E5E5E),
        shadow: Color(0xFF2A2A2A),
        text: Color(0xFFFFFFFF),
      );
    case KeyTheme.white:
      return const _KeyColors(
        top: Color(0xFFEAEAEA),
        bottom: Color(0xFFC8C8C8),
        shadow: Color(0xFF888888),
        text: Color(0xFF111111),
      );
    case KeyTheme.orange:
      return const _KeyColors(
        top: Color(0xFFC87820),
        bottom: Color(0xFF9A5A10),
        shadow: Color(0xFF5A3008),
        text: Color(0xFFFFFFFF),
      );
    case KeyTheme.red:
      return const _KeyColors(
        top: Color(0xFFC03030),
        bottom: Color(0xFF8A1A1A),
        shadow: Color(0xFF4A0808),
        text: Color(0xFFFFFFFF),
      );
    case KeyTheme.enter:
      return const _KeyColors(
        top: Color(0xFF4A4A4A),
        bottom: Color(0xFF1E1E1E),
        // shadow: Color(0xFF050505),
        shadow: Colors.white10,
        text: Color(0xFFFFFFFF),
      );
  }
}
