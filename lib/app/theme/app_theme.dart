import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// All colors and text styles in one place.
/// Change anything here → whole app updates.
class AppTheme {
  AppTheme._();

  // ── Brand Colors ──
  static const bg         = Color(0xFF0C0C18);
  static const surface    = Color(0xFF13131F);
  static const surface2   = Color(0xFF1C1C2A);
  static const border     = Color(0xFF2A2A3A);

  static const accent     = Color(0xFF2870D8);  // Blue
  static const accentGlow = Color(0xFF52AAFF);
  static const orange     = Color(0xFFC87820);  // Ops keys
  static const green      = Color(0xFF38AC38);  // Alpha key
  static const red        = Color(0xFFC03030);  // Delete key

  // LCD screen colors
  static const lcdBg      = Color(0xFFB9CA8A);
  static const lcdText    = Color(0xFF182008);
  static const lcdMuted   = Color(0xFF4A6520);
  static const lcdDim     = Color(0xFF6A8530);

  // Key colors
  static const keyDark    = Color(0xFF2C2C2C);
  static const keyBlue    = Color(0xFF1E5AAC);
  static const keyWhite   = Color(0xFFD8D8D8);
  static const keyGray    = Color(0xFF5E5E5E);

  static const textPrimary   = Color(0xFFF0F0F5);
  static const textSecondary = Color(0xFF8888A0);
  static const textMuted     = Color(0xFF484858);

  // ── Typography ──
  static TextStyle mono(double size, {Color? color, FontWeight? weight}) =>
      GoogleFonts.shareTechMono(
        fontSize: size,
        color: color ?? textPrimary,
        fontWeight: weight ?? FontWeight.w400,
      );

  static TextStyle display(double size, {Color? color, FontWeight? weight}) =>
      GoogleFonts.barlowCondensed(
        fontSize: size,
        color: color ?? textPrimary,
        fontWeight: weight ?? FontWeight.w700,
      );

  static TextStyle body(double size, {Color? color, FontWeight? weight}) =>
      GoogleFonts.dmSans(
        fontSize: size,
        color: color ?? textPrimary,
        fontWeight: weight ?? FontWeight.w400,
      );

  // ── Theme Data ──
  static ThemeData get dark => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: bg,
    colorScheme: const ColorScheme.dark(
      primary: accent,
      surface: surface,
      background: bg,
    ),
    textTheme: GoogleFonts.dmSansTextTheme(
      ThemeData.dark().textTheme,
    ),
    useMaterial3: true,
  );
}
