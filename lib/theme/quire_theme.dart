import 'package:flutter/material.dart';

import 'quire_palette.dart';

/// Type and Material theme for both light modes.
abstract final class QuireTheme {
  static const textFamily = 'Literata';
  static const typedFamily = 'CourierPrime';

  static ThemeData daylight() =>
      _build(QuirePalette.daylight, Brightness.light);
  static ThemeData lamplight() =>
      _build(QuirePalette.lamplight, Brightness.dark);

  static TextStyle _literata(double size, double weight, double height) =>
      TextStyle(
        fontFamily: textFamily,
        fontSize: size,
        height: height,
        fontWeight: FontWeight.values[(weight ~/ 100) - 1],
        fontVariations: [FontVariation('wght', weight)],
      );

  /// Typed card details: dates, counts, labels. Courier Prime, as a typed
  /// catalog card would carry them.
  static TextStyle typed(Color color, {double size = 12}) => TextStyle(
    fontFamily: typedFamily,
    fontSize: size,
    height: 1.2,
    letterSpacing: 0.6,
    color: color,
  );

  static ThemeData _build(QuirePalette p, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: p.box,
      onPrimary: p.onBox,
      primaryContainer: p.box,
      onPrimaryContainer: p.onBox,
      secondary: p.stamp,
      onSecondary: p.card,
      surface: p.ground,
      onSurface: p.onGround,
      onSurfaceVariant: p.inkSoft,
      surfaceContainerLowest: p.card,
      surfaceContainerLow: p.card,
      surfaceContainer: p.card,
      surfaceContainerHigh: p.card,
      surfaceContainerHighest: p.card,
      outline: p.inkSoft,
      outlineVariant: p.ruling,
      error: p.headRule,
      onError: p.card,
    );

    final text = TextTheme(
      // Section heads on the ground: the big step in the scale.
      headlineMedium: _literata(28, 620, 1.1),
      headlineSmall: _literata(26, 640, 1.15),
      titleMedium: _literata(18, 500, 1.25),
      titleSmall: _literata(15, 560, 1.25),
      bodyLarge: _literata(17, 400, 1.65),
      bodyMedium: _literata(15, 400, 1.5),
      labelLarge: _literata(15, 600, 1.2),
    ).apply(bodyColor: p.ink, displayColor: p.onGround);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.ground,
      fontFamily: textFamily,
      textTheme: text,
      extensions: [p],
      appBarTheme: AppBarTheme(
        backgroundColor: p.box,
        foregroundColor: p.onBox,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: text.headlineSmall!.copyWith(color: p.onBox),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: p.fab,
        foregroundColor: p.onFab,
        extendedTextStyle: text.labelLarge,
        elevation: 3,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.ink,
        contentTextStyle: text.bodyMedium!.copyWith(color: p.card),
        behavior: SnackBarBehavior.floating,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.stamp,
        selectionColor: p.stamp.withValues(alpha: 0.28),
        selectionHandleColor: p.stamp,
      ),
    );
  }
}
