import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_quill/flutter_quill.dart';

import '../features/account/account_screens.dart';
import '../theme/quire_theme.dart';

/// Root widget. Light mode is local state until Settings exist (Phase 10).
class QuireApp extends StatefulWidget {
  const QuireApp({super.key});

  @override
  State<QuireApp> createState() => _QuireAppState();
}

class _QuireAppState extends State<QuireApp> with WidgetsBindingObserver {
  bool _lamplight = false;

  /// The phone's "Remove animations" setting.
  bool get _still => WidgetsBinding
      .instance
      .platformDispatcher
      .accessibilityFeatures
      .disableAnimations;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAccessibilityFeatures() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quire',
      debugShowCheckedModeBanner: false,
      theme: QuireTheme.daylight(still: _still),
      darkTheme: QuireTheme.lamplight(still: _still),
      themeMode: _lamplight ? ThemeMode.dark : ThemeMode.light,
      themeAnimationDuration: _still
          ? Duration.zero
          : const Duration(milliseconds: 400),
      themeAnimationCurve: Curves.easeOutCubic,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        FlutterQuillLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en')],
      home: AppGate(
        lamplight: _lamplight,
        onToggleLamp: () => setState(() => _lamplight = !_lamplight),
      ),
    );
  }
}
