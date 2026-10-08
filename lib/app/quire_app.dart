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

class _QuireAppState extends State<QuireApp> {
  bool _lamplight = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quire',
      debugShowCheckedModeBanner: false,
      theme: QuireTheme.daylight(),
      darkTheme: QuireTheme.lamplight(),
      themeMode: _lamplight ? ThemeMode.dark : ThemeMode.light,
      themeAnimationDuration: const Duration(milliseconds: 400),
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
