import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// How the light is chosen (docs/design/15 §4 Light).
enum LightMode { automatic, daylight, lamplight }

/// This phone's preferences. They stay on the phone: they describe the
/// phone and its owner's habits, not the notebook.
class Settings {
  const Settings({
    this.light = LightMode.automatic,
    this.overrideLamp,
    this.overrideUntil,
    this.launchScreen = true,
    this.vibration = true,
  });

  final LightMode light;

  /// The Shelf lamp's temporary choice, until [overrideUntil].
  final bool? overrideLamp;
  final DateTime? overrideUntil;
  final bool launchScreen;
  final bool vibration;

  /// Lamplight from 6 PM to 6 AM, unless fixed in Settings; a lamp
  /// choice on the Shelf wins until the next 6 AM or 6 PM.
  bool lamplightAt(DateTime now) {
    final until = overrideUntil;
    if (overrideLamp != null && until != null && now.isBefore(until)) {
      return overrideLamp!;
    }
    return switch (light) {
      LightMode.daylight => false,
      LightMode.lamplight => true,
      LightMode.automatic => isEvening(now),
    };
  }

  static bool isEvening(DateTime now) => now.hour >= 18 || now.hour < 6;

  /// The next 6 AM or 6 PM after [now].
  static DateTime nextSwitch(DateTime now) {
    final six = DateTime(now.year, now.month, now.day, 6);
    final eighteen = DateTime(now.year, now.month, now.day, 18);
    if (now.isBefore(six)) return six;
    if (now.isBefore(eighteen)) return eighteen;
    return six.add(const Duration(days: 1));
  }

  Settings copyWith({
    LightMode? light,
    bool? Function()? overrideLamp,
    DateTime? Function()? overrideUntil,
    bool? launchScreen,
    bool? vibration,
  }) => Settings(
    light: light ?? this.light,
    overrideLamp: overrideLamp == null ? this.overrideLamp : overrideLamp(),
    overrideUntil: overrideUntil == null ? this.overrideUntil : overrideUntil(),
    launchScreen: launchScreen ?? this.launchScreen,
    vibration: vibration ?? this.vibration,
  );
}

/// Loaded before the first frame in main(); null in tests (defaults,
/// nothing saved).
final prefsProvider = Provider<SharedPreferences?>((ref) => null);

/// The clock, so tests can set the hour.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

class SettingsController extends Notifier<Settings> {
  SharedPreferences? get _prefs => ref.read(prefsProvider);

  @override
  Settings build() {
    final p = ref.watch(prefsProvider);
    if (p == null) return const Settings();
    final until = p.getInt('light.until');
    return Settings(
      light: LightMode.values.firstWhere(
        (m) => m.name == p.getString('light'),
        orElse: () => LightMode.automatic,
      ),
      overrideLamp: p.getBool('light.lamp'),
      overrideUntil: until == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(until),
      launchScreen: p.getBool('launchScreen') ?? true,
      vibration: p.getBool('vibration') ?? true,
    );
  }

  /// Settings fixes the light; any temporary lamp choice ends.
  void setLight(LightMode mode) {
    state = state.copyWith(
      light: mode,
      overrideLamp: () => null,
      overrideUntil: () => null,
    );
    _prefs
      ?..setString('light', mode.name)
      ..remove('light.lamp')
      ..remove('light.until');
  }

  /// The Shelf lamp: the other light, until the next 6 AM or 6 PM.
  void toggleLamp() {
    final now = ref.read(clockProvider)();
    final lamp = !state.lamplightAt(now);
    final until = Settings.nextSwitch(now);
    state = state.copyWith(
      overrideLamp: () => lamp,
      overrideUntil: () => until,
    );
    _prefs
      ?..setBool('light.lamp', lamp)
      ..setInt('light.until', until.millisecondsSinceEpoch);
  }

  void setLaunchScreen(bool on) {
    state = state.copyWith(launchScreen: on);
    _prefs?.setBool('launchScreen', on);
  }

  void setVibration(bool on) {
    state = state.copyWith(vibration: on);
    _prefs?.setBool('vibration', on);
  }
}

final settingsProvider = NotifierProvider<SettingsController, Settings>(
  SettingsController.new,
);

/// Vibration only on the signature moments (docs/design/11 §11.2), and
/// never when the Vibration switch is off.
class Haptics {
  const Haptics(this.on);

  final bool on;

  /// Checking a checklist item.
  void tick() => _play(HapticFeedback.selectionClick);

  /// The wax seal pressing on.
  void press() => _play(HapticFeedback.heavyImpact);

  /// Pages sewn into a notebook: two soft pulses.
  void thread() {
    if (!on) return;
    HapticFeedback.lightImpact();
    Future<void>.delayed(
      const Duration(milliseconds: 120),
      HapticFeedback.lightImpact,
    );
  }

  /// Picking something up to drag; unsealing; adding to a spine.
  void light() => _play(HapticFeedback.lightImpact);

  /// A wrong password: a soft double.
  void wrong() {
    if (!on) return;
    HapticFeedback.selectionClick();
    Future<void>.delayed(
      const Duration(milliseconds: 90),
      HapticFeedback.selectionClick,
    );
  }

  void _play(Future<void> Function() feedback) {
    if (on) feedback();
  }
}

final hapticsProvider = Provider<Haptics>(
  (ref) => Haptics(ref.watch(settingsProvider.select((s) => s.vibration))),
);
