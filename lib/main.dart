import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/quire_app.dart';
import 'app/settings.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  // iOS uses the registered Apple app in the bundled GoogleService-Info.plist.
  // Android keeps its existing FlutterFire configuration.
  await Firebase.initializeApp(
    options: !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS
        ? null
        : DefaultFirebaseOptions.currentPlatform,
  );
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [prefsProvider.overrideWithValue(prefs)],
      child: const QuireApp(),
    ),
  );
}
