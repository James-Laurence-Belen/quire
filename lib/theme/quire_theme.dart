import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'quire_palette.dart';

/// Type and Material theme for both light modes. One family: Libre Caslon
/// Text (docs/design/07-design-system.md §7.2).
abstract final class QuireTheme {
  static const family = 'LibreCaslonText';

  /// [still] follows the phone's "Remove animations" setting.
  static ThemeData daylight({bool still = false}) =>
      _build(QuirePalette.daylight, Brightness.light, still);
  static ThemeData lamplight({bool still = false}) =>
      _build(QuirePalette.lamplight, Brightness.dark, still);

  static TextStyle caslon(
    double size, {
    double weight = 400,
    double height = 1.3,
    bool italic = false,
    double tracking = 0,
  }) => TextStyle(
    fontFamily: family,
    fontSize: size,
    height: height,
    letterSpacing: tracking,
    fontStyle: italic ? FontStyle.italic : FontStyle.normal,
    fontWeight: FontWeight.values[(weight ~/ 100) - 1],
    fontVariations: [FontVariation('wght', weight)],
  );

  static ThemeData _build(QuirePalette p, Brightness brightness, bool still) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: p.ink,
      onPrimary: p.paper,
      secondary: p.brass,
      onSecondary: p.paper,
      surface: p.paper,
      onSurface: p.ink,
      onSurfaceVariant: p.inkSoft,
      surfaceContainerLowest: p.paperRaised,
      surfaceContainerLow: p.paperRaised,
      surfaceContainer: p.paperRaised,
      surfaceContainerHigh: p.paperRaised,
      surfaceContainerHighest: p.paperRaised,
      outline: p.thread,
      outlineVariant: p.rule,
      error: p.ink,
      onError: p.paper,
    );

    final text = TextTheme(
      // Display: page titles. Headline: section heads on the shelf.
      displaySmall: caslon(30, weight: 500, height: 1.2),
      headlineSmall: caslon(28, weight: 600, height: 1.1),
      titleLarge: caslon(22, weight: 500, height: 1.25),
      titleMedium: caslon(18, weight: 500, height: 1.3),
      bodyLarge: caslon(18, height: 30 / 18),
      bodyMedium: caslon(15, height: 1.45),
      labelLarge: caslon(15, weight: 600, height: 1.2),
      labelSmall: caslon(14, italic: true, height: 1.4),
    ).apply(bodyColor: p.ink, displayColor: p.ink);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.paper,
      fontFamily: family,
      textTheme: text,
      extensions: [p],
      splashFactory: InkSparkle.splashFactory,
      // Back can be peeked at with the system gesture; with animations
      // removed, pages simply fade in and out.
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          TargetPlatform.android: still
              ? const _FadeTransitions()
              : const PredictiveBackPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: p.paper,
        foregroundColor: p.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        // Status bar icons in ink by day, paper by night.
        systemOverlayStyle: p.night
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        titleTextStyle: caslon(
          24,
          weight: 600,
          height: 1.1,
        ).copyWith(color: p.ink),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: p.paperRaised,
        textStyle: text.bodyMedium,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.ink,
        contentTextStyle: text.bodyMedium!.copyWith(color: p.paper),
        behavior: SnackBarBehavior.floating,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.ink,
        selectionColor: p.brass.withValues(alpha: 0.3),
        selectionHandleColor: p.brass,
      ),
    );
  }
}

class _FadeTransitions extends PageTransitionsBuilder {
  const _FadeTransitions();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => FadeTransition(opacity: animation, child: child);
}
