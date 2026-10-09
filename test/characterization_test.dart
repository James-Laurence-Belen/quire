import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quire/app/quire_app.dart';
import 'package:quire/app/settings.dart';
import 'package:quire/data/library.dart';
import 'package:quire/data/session.dart';
import 'package:quire/data/store.dart';
import 'package:quire/features/index/index_screen.dart';
import 'package:quire/features/notebook/notebook_screen.dart';
import 'package:quire/features/organize/sheets.dart';
import 'package:quire/features/settings/settings_screen.dart';
import 'package:quire/theme/quire_palette.dart';

import 'support.dart';

/// Locks in today's behaviour of screens and sheets with little coverage,
/// so refactoring them can be checked against it.
void main() {
  /// The signed-in app over the sample library, with [screen] pushed over
  /// the Shelf.
  Future<ProviderContainer> pumpScreen(
    WidgetTester tester,
    Widget? screen,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...testOverrides(MemoryNoteStore(sampleItems())),
          authUserProvider.overrideWith((ref) => Stream.value(null)),
        ],
        child: const QuireApp(),
      ),
    );
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.text('Notebooks')),
    );
    if (screen != null) {
      final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
      unawaited(nav.push(MaterialPageRoute<void>(builder: (_) => screen)));
      await tester.pumpAndSettle();
    }
    return container;
  }

  testWidgets('Notebook screen: name, count and folio contents', (
    tester,
  ) async {
    await pumpScreen(tester, const NotebookScreen(notebookId: 'n0'));
    expect(find.text('Travel'), findsOneWidget);
    expect(find.text('I · 1 page'), findsOneWidget);
    expect(find.text('f.1'), findsOneWidget);
    expect(find.text('Lisbon, day 3'), findsOneWidget);
    expect(find.bySemanticsLabel('New page in Travel'), findsOneWidget);
  });

  testWidgets('Index: tags before typing, then grouped results', (
    tester,
  ) async {
    await pumpScreen(tester, const IndexScreen());
    expect(find.text('Tags'), findsOneWidget);
    expect(find.text('errands'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'trav');
    await tester.pumpAndSettle();
    expect(find.text('Travel', findRichText: true), findsOneWidget);
    expect(find.text('None'), findsOneWidget); // no pages match

    await tester.enterText(find.byType(TextField), 'scarf');
    await tester.pumpAndSettle();
    expect(
      find.text('Birthday ideas for Mum', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('Settings: light, launch screen and vibration change', (
    tester,
  ) async {
    final c = await pumpScreen(tester, const SettingsScreen());
    expect(c.read(settingsProvider).launchScreen, isTrue);
    await tester.tap(find.text('Show launch screen'));
    await tester.pump();
    expect(c.read(settingsProvider).launchScreen, isFalse);

    await tester.tap(find.text('Gentle vibrations'));
    await tester.pump();
    expect(c.read(settingsProvider).vibration, isFalse);

    await tester.tap(find.text('Lamplight').last);
    await tester.pumpAndSettle();
    expect(c.read(settingsProvider).light, LightMode.lamplight);
  });

  testWidgets('Seal sheet refuses passwords that differ', (tester) async {
    await pumpScreen(tester, null);
    var sealed = false;
    final context = tester.element(find.text('Notebooks'));
    unawaited(
      showSealSheet(
        context,
        title: 'Grocery list',
        onSeal: (_) async => sealed = true,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Seal "Grocery list"'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'one');
    await tester.enterText(find.byType(TextField).at(1), 'two');
    await tester.tap(find.text('Seal'));
    await tester.pumpAndSettle();
    expect(find.text("Passwords don't match."), findsOneWidget);
    expect(sealed, isFalse);
  });

  testWidgets('Notebook sheet returns the name and chosen cloth', (
    tester,
  ) async {
    await pumpScreen(tester, null);
    final context = tester.element(find.text('Notebooks'));
    (String, Cloth)? made;
    unawaited(showNotebookSheet(context).then((r) => made = r));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '  Poems  ');
    await tester.tap(find.bySemanticsLabel('Burgundy'));
    await tester.pump();
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    expect(made, ('Poems', Cloth.burgundy));
  });

  testWidgets('Hold a desk sheet, then Pin: the page is pinned', (
    tester,
  ) async {
    final c = await pumpScreen(tester, null);
    final sheet = find.bySemanticsLabel(
      RegExp('^Birthday ideas for Mum, loose page'),
    );
    await tester.scrollUntilVisible(
      sheet,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.longPress(sheet);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pin'));
    await tester.pumpAndSettle();
    final page = c
        .read(libraryProvider)
        .pages
        .firstWhere((p) => p.title == 'Birthday ideas for Mum');
    expect(page.pinned, isTrue);
  });
}
