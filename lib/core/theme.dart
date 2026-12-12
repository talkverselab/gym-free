import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Gym Free design tokens — the spec is design/tokens/tokens.md (review
/// 2026-12-12, 5.2·5.4·5.6). Colours are picked by role, not by hue.
class GfColors {
  // surfaces and text
  static const bg = Color(0xFF0A0C10);
  static const surface = Color(0xFF151A22);
  static const surfaceHi = Color(0xFF1E2530);
  static const text = Color(0xFFF2F5F7);
  static const textDim = Color(0xFF8B94A3);

  // roles
  /// Lime: the thing to do and what is selected (main button, selected chip
  /// and tab, done marks, progress ring). Text on it is [onAction].
  static const action = Color(0xFFC6FF4A);
  static const onAction = Color(0xFF000000);

  /// Cyan: "the camera counts this" — one meaning only.
  static const camera = Color(0xFF4AE3FF);

  /// Orange: a warning the user can still act on.
  static const warn = Color(0xFFFF8A4A);

  /// Red: errors and delete confirmations only.
  static const error = Color(0xFFFF5A6E);

  // Old names, kept while the screens move over to the role names above.
  static const neon = action;
  static const cyan = camera;
  static const orange = warn;
  static const danger = error;
}

/// Corner radius, three steps (review 5.4).
class GfRadius {
  /// Chips, input fields, small badges.
  static const double sm = 8;

  /// Cards, buttons.
  static const double md = 16;

  /// Bottom-sheet top corners, dialogs.
  static const double lg = 24;

  static BorderRadius get smAll => BorderRadius.circular(sm);
  static BorderRadius get mdAll => BorderRadius.circular(md);
  static BorderRadius get lgAll => BorderRadius.circular(lg);
  static BorderRadius get sheetTop =>
      const BorderRadius.vertical(top: Radius.circular(lg));
}

/// The bundled Korean/Latin face (assets/fonts/pretendard, OFL 1.1).
const kGfFont = 'Pretendard';

/// Type scale, seven steps (review 5.4). Heights are line-height / size.
class GfType {
  static const _tabular = [FontFeature.tabularFigures()];

  /// 96/100 · 800 — the rep count and the timer.
  static const numberL = TextStyle(
      fontFamily: kGfFont,
      fontSize: 96,
      height: 100 / 96,
      fontWeight: FontWeight.w800,
      fontFeatures: _tabular,
      color: GfColors.text);

  /// 40/44 · 700 — summary numbers.
  static const numberM = TextStyle(
      fontFamily: kGfFont,
      fontSize: 40,
      height: 44 / 40,
      fontWeight: FontWeight.w700,
      fontFeatures: _tabular,
      color: GfColors.text);

  /// 24/32 · 700 — screen titles.
  static const title1 = TextStyle(
      fontFamily: kGfFont,
      fontSize: 24,
      height: 32 / 24,
      fontWeight: FontWeight.w700,
      color: GfColors.text);

  /// 18/26 · 600 — card and sheet titles.
  static const title2 = TextStyle(
      fontFamily: kGfFont,
      fontSize: 18,
      height: 26 / 18,
      fontWeight: FontWeight.w600,
      color: GfColors.text);

  /// 15/22 · 400 — descriptions, lists.
  static const body = TextStyle(
      fontFamily: kGfFont,
      fontSize: 15,
      height: 22 / 15,
      fontWeight: FontWeight.w400,
      color: GfColors.text);

  /// 13/18 · 500 — subtitles, field names.
  static const label = TextStyle(
      fontFamily: kGfFont,
      fontSize: 13,
      height: 18 / 13,
      fontWeight: FontWeight.w500,
      color: GfColors.textDim);

  /// 11/14 · 500 — badges.
  static const caption = TextStyle(
      fontFamily: kGfFont,
      fontSize: 11,
      height: 14 / 11,
      fontWeight: FontWeight.w500,
      color: GfColors.textDim);

  /// Bottom-tab names: one step above caption (review 5.5).
  static const tab = TextStyle(
      fontFamily: kGfFont,
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w600,
      color: GfColors.textDim);

  /// Number-ish text inside body copy (sets × reps, weights) keeps its width.
  static TextStyle tabular(TextStyle s) => s.copyWith(fontFeatures: _tabular);
}

ThemeData gfTheme() {
  final base = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    fontFamily: kGfFont,
  );
  final textTheme = base.textTheme.copyWith(
    displayLarge: GfType.numberL,
    displayMedium: GfType.numberM,
    displaySmall: GfType.numberM,
    headlineLarge: GfType.title1,
    headlineMedium: GfType.title1,
    headlineSmall: GfType.title1,
    titleLarge: GfType.title1,
    titleMedium: GfType.title2,
    titleSmall: GfType.title2.copyWith(fontSize: 15, height: 22 / 15),
    bodyLarge: GfType.body,
    bodyMedium: GfType.body,
    bodySmall: GfType.label,
    labelLarge: GfType.label.copyWith(color: GfColors.text),
    labelMedium: GfType.label,
    labelSmall: GfType.caption,
  );
  // Selected chips are lime with black text everywhere (the old theme left
  // the label white on lime — screens 71, 74).
  final chipLabel = WidgetStateColor.resolveWith((s) {
    if (s.contains(WidgetState.disabled)) return GfColors.textDim;
    if (s.contains(WidgetState.selected)) return GfColors.onAction;
    return GfColors.text;
  });
  const button = TextStyle(
      fontFamily: kGfFont, fontWeight: FontWeight.w700, fontSize: 16);
  return base.copyWith(
    scaffoldBackgroundColor: GfColors.bg,
    textTheme: textTheme,
    // Galaxy and iPhone both: iOS gets the edge-swipe-to-go-back transition,
    // Android the Material one. Adaptive dialogs/switches read the same
    // platform, so the rest of the app follows without per-screen code.
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: ZoomPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
    }),
    cupertinoOverrideTheme: const CupertinoThemeData(
      brightness: Brightness.dark,
      primaryColor: GfColors.action,
      textTheme: CupertinoTextThemeData(
        textStyle: TextStyle(fontFamily: kGfFont, color: GfColors.text),
      ),
    ),
    colorScheme: base.colorScheme.copyWith(
      primary: GfColors.action,
      onPrimary: GfColors.onAction,
      secondary: GfColors.camera,
      onSecondary: GfColors.onAction,
      surface: GfColors.surface,
      onSurface: GfColors.text,
      onSurfaceVariant: GfColors.textDim,
      secondaryContainer: GfColors.surfaceHi,
      onSecondaryContainer: GfColors.text,
      error: GfColors.error,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: GfColors.bg,
      foregroundColor: GfColors.text,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: GfType.title2,
    ),
    cardTheme: CardThemeData(
      color: GfColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: GfRadius.mdAll),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: GfColors.action,
        foregroundColor: GfColors.onAction,
        disabledBackgroundColor: GfColors.surfaceHi,
        disabledForegroundColor: GfColors.textDim,
        textStyle: button,
        minimumSize: const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: GfRadius.mdAll),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: GfColors.action,
        side: const BorderSide(color: GfColors.action, width: 1.4),
        textStyle: button.copyWith(fontSize: 15),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: GfRadius.mdAll),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: GfColors.action,
        textStyle: button.copyWith(fontSize: 15, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: GfRadius.smAll),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: GfColors.surfaceHi,
      selectedColor: GfColors.action,
      checkmarkColor: GfColors.onAction,
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: GfRadius.smAll),
      labelStyle: GfType.label.copyWith(color: chipLabel),
      secondaryLabelStyle: GfType.label.copyWith(color: GfColors.onAction),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: GfColors.surface,
      labelStyle: GfType.label,
      hintStyle: GfType.body.copyWith(color: GfColors.textDim),
      border: OutlineInputBorder(
        borderRadius: GfRadius.smAll,
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: GfRadius.smAll,
        borderSide: const BorderSide(color: GfColors.action, width: 1.5),
      ),
    ),
    // Sheets are opaque so the screen behind never shows through (44).
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: GfColors.surface,
      modalBackgroundColor: GfColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: GfRadius.sheetTop),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: GfColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: GfRadius.lgAll),
      titleTextStyle: GfType.title2,
      contentTextStyle: GfType.body,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: GfColors.surfaceHi,
      contentTextStyle: GfType.body,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: GfRadius.smAll),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: GfColors.surface,
      selectedItemColor: GfColors.action,
      unselectedItemColor: GfColors.textDim,
    ),
  );
}
