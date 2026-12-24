import 'package:flutter/material.dart';
import 'riff_palette.dart';

ThemeData lightTheme() => _theme(Brightness.light);

ThemeData darkTheme() => _theme(Brightness.dark);

/// Mostly for what Flutter draws itself (pickers, menus, text selection). The
/// app's own widgets read [RiffPalette] and [RiffText] directly.
ThemeData _theme(Brightness brightness) {
  final p = RiffPalette.forBrightness(brightness);
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: 'Manrope',
    fontFamilyFallback: const ['Cairo'],
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: p.accentText,
      onPrimary: brightness == Brightness.dark ? RiffPalette.ink : Colors.white,
      secondary: RiffPalette.accent,
      onSecondary: RiffPalette.ink,
      surface: p.surface,
      onSurface: p.text,
      onSurfaceVariant: p.muted,
      surfaceContainerHighest: p.raised,
      outline: p.line,
      error: p.error,
      onError: p.background,
    ),
    scaffoldBackgroundColor: p.background,
    appBarTheme: AppBarTheme(
      backgroundColor: p.background,
      foregroundColor: p.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: RiffText.s18.copyWith(color: p.text),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: RiffPalette.accent,
        foregroundColor: RiffPalette.ink,
        elevation: 0,
        shape: const StadiumBorder(),
        textStyle: RiffText.label,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.text,
        side: BorderSide(color: p.line, width: 1.5),
        shape: const StadiumBorder(),
        textStyle: RiffText.label,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: border(p.line),
      enabledBorder: border(p.line),
      focusedBorder: border(p.accentText, 1.5),
      hintStyle: TextStyle(color: p.muted),
    ),
    cardTheme: CardThemeData(
      color: p.surface,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
    ),
    drawerTheme: DrawerThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
    ),
    dividerColor: p.line,
    progressIndicatorTheme: ProgressIndicatorThemeData(color: p.accentText),
    tabBarTheme: TabBarThemeData(indicatorColor: p.accentText),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: p.accentText,
      selectionColor: RiffPalette.accent.withValues(alpha: .35),
      selectionHandleColor: p.accentText,
    ),
  );
}
