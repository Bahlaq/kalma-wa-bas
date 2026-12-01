import 'package:flutter/material.dart';

/// Sporty red + royal blue night stadium palette.
class Usa94Colors {
  static const Color bg = Color(0xFF07101F);
  static const Color paper = Color(0xFF101B33);
  static const Color surface = Color(0xFF162445);
  static const Color ink = Color(0xFFF5F7FB);
  static const Color muted = Color(0xFF9AA8C2);
  static const Color lime = Color(0xFFFFD54F); // gold accent (kept name for call sites)
  static const Color gold = Color(0xFFFFD54F);
  static const Color red = Color(0xFFE53935);
  static const Color royal = Color(0xFF1E4DB7);
  static const Color blueDeep = Color(0xFF0B2A6B);
  static const Color line = Color(0xFF2A3B63);
}

ThemeData buildUsa94Theme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: Usa94Colors.royal,
      secondary: Usa94Colors.gold,
      surface: Usa94Colors.paper,
      onPrimary: Usa94Colors.ink,
      onSecondary: Usa94Colors.bg,
      onSurface: Usa94Colors.ink,
      error: Usa94Colors.red,
    ),
    scaffoldBackgroundColor: Usa94Colors.bg,
  );

  return base.copyWith(
    appBarTheme: const AppBarTheme(
      backgroundColor: Usa94Colors.bg,
      foregroundColor: Usa94Colors.ink,
      elevation: 0,
      centerTitle: false,
      surfaceTintColor: Colors.transparent,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Usa94Colors.red,
        foregroundColor: Usa94Colors.ink,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 0,
        textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Usa94Colors.ink,
        backgroundColor: Usa94Colors.surface,
        minimumSize: const Size.fromHeight(52),
        side: const BorderSide(color: Usa94Colors.line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: Usa94Colors.gold),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Usa94Colors.surface,
      selectedColor: Usa94Colors.royal,
      labelStyle: const TextStyle(color: Usa94Colors.ink, fontWeight: FontWeight.w700),
      side: const BorderSide(color: Usa94Colors.line),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Usa94Colors.surface,
      floatingLabelBehavior: FloatingLabelBehavior.always,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Usa94Colors.line, width: 1.4),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Usa94Colors.line, width: 1.4),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Usa94Colors.gold, width: 2),
      ),
      labelStyle: const TextStyle(
        color: Usa94Colors.gold,
        fontWeight: FontWeight.w700,
      ),
      floatingLabelStyle: const TextStyle(
        color: Usa94Colors.gold,
        fontWeight: FontWeight.w700,
      ),
      hintStyle: const TextStyle(color: Usa94Colors.muted),
    ),
    textTheme: base.textTheme.apply(
      bodyColor: Usa94Colors.ink,
      displayColor: Usa94Colors.ink,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: Usa94Colors.gold,
      selectionColor: Color(0x551E4DB7),
      selectionHandleColor: Usa94Colors.gold,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Usa94Colors.paper,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    dividerColor: Usa94Colors.line,
  );
}
