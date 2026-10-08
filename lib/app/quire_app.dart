import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/library.dart';
import '../features/account/account_screens.dart';
import '../theme/quire_theme.dart';
import 'launch.dart';
import 'settings.dart';

/// Root widget: the light (by the clock, Settings and the Shelf lamp),
/// resealing when the phone is left, and the launch screen.
class QuireApp extends ConsumerStatefulWidget {
  const QuireApp({super.key});

  @override
  ConsumerState<QuireApp> createState() => _QuireAppState();
}

class _QuireAppState extends ConsumerState<QuireApp>
    with WidgetsBindingObserver {
  static const _window = MethodChannel('quire/window');

  Timer? _lightTimer;
  late bool _launching = ref.read(settingsProvider).launchScreen;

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
    _lightTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAccessibilityFeatures() => setState(() {});

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      // Screen off or another app: every open seal closes.
      case AppLifecycleState.hidden || AppLifecycleState.paused:
        ref.read(libraryProvider.notifier).lockAll();
      case AppLifecycleState.resumed:
        ref.read(libraryProvider.notifier).purge();
        setState(() {});
      default:
    }
  }

  /// Re-reads the light at the next 6 AM or 6 PM (or when the lamp's
  /// choice runs out).
  void _scheduleLight(Settings s, DateTime now) {
    _lightTimer?.cancel();
    var next = Settings.nextSwitch(now);
    final until = s.overrideUntil;
    if (until != null && until.isAfter(now) && until.isBefore(next)) {
      next = until;
    }
    _lightTimer = Timer(
      next.difference(now) + const Duration(seconds: 1),
      () => mounted ? setState(() {}) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final now = ref.watch(clockProvider)();
    final lamplight = settings.lamplightAt(now);
    _scheduleLight(settings, now);

    // An open seal keeps its page out of the recent-apps preview and
    // screenshots.
    ref.listen(libraryProvider.select((s) => s.open.isNotEmpty), (_, open) {
      _window.invokeMethod<void>('setSecure', open).catchError((_) {});
    });

    return MaterialApp(
      title: 'Quire',
      debugShowCheckedModeBanner: false,
      theme: QuireTheme.daylight(still: _still),
      darkTheme: QuireTheme.lamplight(still: _still),
      themeMode: lamplight ? ThemeMode.dark : ThemeMode.light,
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
      builder: (context, child) => Stack(
        children: [
          ?child,
          if (_launching)
            LaunchCover(onDone: () => setState(() => _launching = false)),
        ],
      ),
      home: const AppGate(),
    );
  }
}
