import 'package:flutter/material.dart';
import 'colors.dart';

ThemeData buildLightTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: purple40,
    brightness: Brightness.light,
  ).copyWith(
    primary: purple40,
    onPrimary: Colors.white,
    primaryContainer: purple90,
    onPrimaryContainer: purple10,
    secondary: purpleGrey40,
    tertiary: pink40,
  );
  return _build(scheme);
}

ThemeData buildDarkTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: purple80,
    brightness: Brightness.dark,
  ).copyWith(
    primary: purple80,
    onPrimary: purple10,
    primaryContainer: purple30,
    onPrimaryContainer: purple90,
    secondary: purpleGrey80,
    tertiary: pink80,
  );
  return _build(scheme);
}

ThemeData _build(ColorScheme scheme) {
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    scaffoldBackgroundColor: scheme.background,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: scheme.surface,
      elevation: 2,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    textTheme: const TextTheme(
      displayLarge: TextStyle(fontSize: 57, fontWeight: FontWeight.bold, height: 64 / 57, letterSpacing: -0.25),
      headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, height: 40 / 32),
      headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w600, height: 36 / 28),
      headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, height: 32 / 24),
      titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, height: 28 / 22),
      titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, height: 24 / 16, letterSpacing: 0.15),
      titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, height: 20 / 14, letterSpacing: 0.1),
      bodyLarge: TextStyle(fontSize: 16, height: 24 / 16, letterSpacing: 0.5),
      bodyMedium: TextStyle(fontSize: 14, height: 20 / 14, letterSpacing: 0.25),
      bodySmall: TextStyle(fontSize: 12, height: 16 / 12, letterSpacing: 0.4),
      labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, height: 20 / 14, letterSpacing: 0.1),
      labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, height: 16 / 12, letterSpacing: 0.5),
      labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, height: 16 / 11, letterSpacing: 0.5),
    ),
  );
}
