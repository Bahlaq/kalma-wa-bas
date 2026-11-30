import 'package:flutter/material.dart';

/// Modern stadium sports palette — pitch night + volt accent.
class Usa94Colors {
  static const Color bg = Color(0xFF07140F);
  static const Color paper = Color(0xFF0F241C);
  static const Color surface = Color(0xFF143028);
  static const Color ink = Color(0xFFF4F7F5);
  static const Color muted = Color(0xFF9BB0A6);
  static const Color lime = Color(0xFFC8F542);
  static const Color gold = Color(0xFFC8F542);
  static const Color red = Color(0xFFFF4D6D);
  static const Color royal = Color(0xFF1FAF6B);
  static const Color blueDeep = Color(0xFF0E7A4C);
  static const Color line = Color(0xFF1E3D32);
}

ThemeData buildUsa94Theme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: Usa94Colors.royal,
      secondary: Usa94Colors.lime,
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
        backgroundColor: Usa94Colors.lime,
        foregroundColor: Usa94Colors.bg,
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
      style: TextButton.styleFrom(foregroundColor: Usa94Colors.lime),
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
      fillColor: const Color(0xFF1A3A2E),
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
        borderSide: const BorderSide(color: Usa94Colors.lime, width: 2),
      ),
      labelStyle: const TextStyle(
        color: Usa94Colors.lime,
        fontWeight: FontWeight.w700,
      ),
      floatingLabelStyle: const TextStyle(
        color: Usa94Colors.lime,
        fontWeight: FontWeight.w700,
      ),
      hintStyle: const TextStyle(color: Usa94Colors.muted),
    ),
    textTheme: base.textTheme.apply(
      bodyColor: Usa94Colors.ink,
      displayColor: Usa94Colors.ink,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: Usa94Colors.lime,
      selectionColor: Color(0x5531AF6B),
      selectionHandleColor: Usa94Colors.lime,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Usa94Colors.paper,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    dividerColor: Usa94Colors.line,
  );
}
