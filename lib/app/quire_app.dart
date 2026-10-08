import 'package:flutter/material.dart';

/// Root widget.
///
/// Phase 0 placeholder: shows a blank paper page. The full Daylight/Lamplight
/// themes (docs/design/07-design-system.md) arrive in Phase 2.
class QuireApp extends StatelessWidget {
  const QuireApp({super.key});

  static const _paper = Color(0xFFEADFCB);
  static const _ink = Color(0xFF2B211A);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quire',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: _paper,
        fontFamily: 'LibreCaslonText',
        colorScheme: ColorScheme.fromSeed(
          seedColor: _ink,
          surface: _paper,
          onSurface: _ink,
        ),
      ),
      home: const Scaffold(
        body: Center(
          child: Text(
            'Quire',
            style: TextStyle(fontSize: 30, color: _ink),
          ),
        ),
      ),
    );
  }
}
