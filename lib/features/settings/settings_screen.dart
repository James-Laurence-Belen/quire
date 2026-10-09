import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/settings.dart';
import '../../data/library.dart';
import '../../data/session.dart';
import '../../theme/quire_palette.dart';
import '../../theme/quire_theme.dart';
import '../../widgets/paper_ui.dart';
import '../organize/actions.dart';

/// W13: light, launch screen, vibration, account, and about.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const version = '1.0';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = QuirePalette.of(context);
    final theme = Theme.of(context);
    final s = ref.watch(settingsProvider);
    final settings = ref.read(settingsProvider.notifier);
    final email = ref.watch(authUserProvider).value?.email;
    final inset = MediaQuery.paddingOf(context).bottom;

    Widget switchRow(
      String label,
      bool value,
      ValueChanged<bool> onChanged, {
      String? detail,
    }) => SwitchListTile(
      value: value,
      onChanged: onChanged,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      title: Text(label, style: theme.textTheme.titleMedium),
      subtitle: detail == null
          ? null
          : Text(
              detail,
              style: theme.textTheme.labelSmall!.copyWith(color: p.inkSoft),
            ),
      activeThumbColor: p.paper,
      activeTrackColor: p.ink,
      inactiveThumbColor: p.inkSoft,
      inactiveTrackColor: p.paperRaised,
      trackOutlineColor: WidgetStatePropertyAll(p.inkSoft),
    );

    return PaperScaffold(
      title: 'Settings',
      body: ListView(
        padding: EdgeInsets.only(bottom: 24 + inset),
        children: [
          const SectionHeading('Light', seed: 83),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 6),
            child: SegmentedButton<LightMode>(
              segments: const [
                ButtonSegment(
                  value: LightMode.automatic,
                  label: Text('Automatic'),
                ),
                ButtonSegment(
                  value: LightMode.daylight,
                  label: Text('Daylight'),
                ),
                ButtonSegment(
                  value: LightMode.lamplight,
                  label: Text('Lamplight'),
                ),
              ],
              selected: {s.light},
              showSelectedIcon: false,
              onSelectionChanged: (v) => settings.setLight(v.single),
              style: SegmentedButton.styleFrom(
                foregroundColor: p.ink,
                selectedForegroundColor: p.paper,
                selectedBackgroundColor: p.ink,
                side: BorderSide(color: p.ink),
                minimumSize: const Size(0, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(3),
                ),
                textStyle: QuireTheme.caslon(15, weight: 600),
              ),
            ),
          ),
          if (s.light == LightMode.automatic)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Text(
                'Lamplight from 6 PM to 6 AM. The lamp on the Shelf switches '
                'until the next change.',
                style: theme.textTheme.labelSmall!.copyWith(color: p.inkSoft),
              ),
            ),
          const SectionHeading('Launch', seed: 89),
          switchRow(
            'Show launch screen',
            s.launchScreen,
            settings.setLaunchScreen,
          ),
          const SectionHeading('Vibration', seed: 97),
          switchRow(
            'Gentle vibrations',
            s.vibration,
            settings.setVibration,
            detail: 'When sealing, sewing pages together and ticking items.',
          ),
          const SectionHeading('Account', seed: 101),
          if (email != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
              child: Text(
                'Signed in as $email. Your pages are encrypted on this phone '
                'with your passphrase before they are saved.',
                style: theme.textTheme.bodyMedium!.copyWith(color: p.inkSoft),
              ),
            ),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            title: Text('Sign out', style: theme.textTheme.titleMedium),
            onTap: () {
              Navigator.of(context).popUntil((r) => r.isFirst);
              ref.read(vaultProvider.notifier).signOut();
            },
          ),
          const SectionHeading('About', seed: 103),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            title: Text(
              'Read the welcome page',
              style: theme.textTheme.titleMedium,
            ),
            trailing: Icon(Icons.chevron_right, color: p.inkSoft),
            onTap: () => _welcome(context, ref),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Text(
              'Version $version',
              style: theme.textTheme.labelSmall!.copyWith(color: p.inkSoft),
            ),
          ),
        ],
      ),
    );
  }

  /// Opens the welcome page, putting a fresh one on the desk if it was
  /// deleted.
  void _welcome(BuildContext context, WidgetRef ref) {
    final library = ref.read(libraryProvider);
    final existing = library.pages
        .where((p) => p.title == 'Welcome to Quire' && !p.locked)
        .firstOrNull;
    if (existing != null) {
      Organize.openPage(context, ref, existing);
      return;
    }
    final lib = ref.read(libraryProvider.notifier);
    final id = lib.createPage();
    final welcome = welcomePage(id, DateTime.now());
    lib.savePage(id, title: welcome.title, body: welcome.body);
    final page = ref.read(libraryProvider).page(id);
    if (page != null) Organize.openPage(context, ref, page);
  }
}
