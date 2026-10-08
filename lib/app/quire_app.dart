import 'package:flutter/material.dart';

import '../features/shelf/shelf_screen.dart';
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
      home: ShelfScreen(
        lamplight: _lamplight,
        onToggleLamp: () => setState(() => _lamplight = !_lamplight),
      ),
    );
  }
}
