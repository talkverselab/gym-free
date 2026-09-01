import 'package:flutter/material.dart';

/// Gym Free dark + neon design tokens.
class GfColors {
  static const bg = Color(0xFF0A0C10);
  static const surface = Color(0xFF151A22);
  static const surfaceHi = Color(0xFF1E2530);
  static const neon = Color(0xFFC6FF4A);
  static const cyan = Color(0xFF4AE3FF);
  static const orange = Color(0xFFFF8A4A);
  static const danger = Color(0xFFFF5A6E);
  static const text = Color(0xFFF2F5F7);
  static const textDim = Color(0xFF8B94A3);
}

ThemeData gfTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: GfColors.bg,
    colorScheme: base.colorScheme.copyWith(
      primary: GfColors.neon,
      secondary: GfColors.cyan,
      surface: GfColors.surface,
      onPrimary: Colors.black,
      onSurface: GfColors.text,
      error: GfColors.danger,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: GfColors.bg,
      foregroundColor: GfColors.text,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: GfColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: GfColors.neon,
        foregroundColor: Colors.black,
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: GfColors.neon,
        side: const BorderSide(color: GfColors.neon, width: 1.4),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: GfColors.surfaceHi,
      selectedColor: GfColors.neon,
      labelStyle: const TextStyle(color: GfColors.text),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: GfColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: GfColors.neon, width: 1.5),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: GfColors.surface,
      selectedItemColor: GfColors.neon,
      unselectedItemColor: GfColors.textDim,
    ),
  );
}
