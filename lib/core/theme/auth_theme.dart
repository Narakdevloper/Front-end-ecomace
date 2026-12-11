import 'package:flutter/widgets.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AuthTheme {
  static bool _isDarkMode = false;

  static void setDarkMode(bool value) => _isDarkMode = value;

  /// Makes a screen rebuild when MaterialApp brightness changes and keeps
  /// this shared palette synchronized with the active Material theme.
  static void bindTo(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (_isDarkMode != isDark) _isDarkMode = isDark;
  }

  static LinearGradient get backgroundGradient => _isDarkMode
      ? const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF17111F), Color(0xFF21172F)],
        )
      : const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFDF8FF), Color(0xFFF3F0FB)],
        );

  static const orbGradient = RadialGradient(
    center: Alignment(-0.3, -0.3),
    colors: [Color(0xFFA78BFA), Color(0xFF7C3AED)],
  );

  static const accent = Color(0xFF7C3AED);
  static const accentLight = Color(0xFFA78BFA);
  static Color get textPrimary =>
      _isDarkMode ? const Color(0xFFF4EFFB) : const Color(0xFF1F1235);
  static Color get textMuted =>
      _isDarkMode ? const Color(0xFFB7AFC7) : const Color(0xFF8A80A3);
  static Color get fieldFill =>
      _isDarkMode ? const Color(0xFF2A2038) : const Color(0xFFF7F5FB);
  static Color get cardWhite =>
      _isDarkMode ? const Color(0xFF21182D) : Colors.white;
  static Color get scaffoldTint =>
      _isDarkMode ? const Color(0xFF17111F) : const Color(0xFFF8F7FC);
  static Color get borderColor =>
      _isDarkMode ? const Color(0xFF3A3048) : const Color(0xFFEDEBF5);

  static LinearGradient get scaffoldGradient => backgroundGradient;

  // ✅ ប្តូរពី Playfair Display (serif) → Plus Jakarta Sans (modern geometric sans)
  // Font នេះជា trend ក្នុង app UI ទំនើបៗឥឡូវ (fintech/e-commerce) — bold,
  // clean, មិនមែន formal/decorative ដូច serif ទេ
  static TextStyle get heading => GoogleFonts.plusJakartaSans(
    fontSize: 26,
    fontWeight: FontWeight.w800,
    color: textPrimary,
    letterSpacing: -0.6,
  );

  static TextStyle get subheading =>
      GoogleFonts.plusJakartaSans(fontSize: 13, color: textMuted);

  static TextStyle get label => GoogleFonts.plusJakartaSans(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
    color: textMuted,
  );

  static TextStyle get body =>
      GoogleFonts.plusJakartaSans(fontSize: 13, color: textPrimary);

  static TextStyle get buttonText => GoogleFonts.plusJakartaSans(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: Colors.white,
    letterSpacing: 0.2,
  );
}
