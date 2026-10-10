import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quire/data/library.dart';
import 'package:quire/data/store.dart';
import 'package:quire/features/page/page_screen.dart';
import 'package:quire/theme/quire_palette.dart';
import 'package:quire/theme/quire_theme.dart';
import 'package:quire/widgets/book_objects.dart';
import 'package:quire/widgets/spine.dart';

import 'support.dart';

/// The app over a store, with access to its provider container.
Future<ProviderContainer> pumpApp(WidgetTester tester, NoteStore store) async {
  await tester.pumpWidget(testApp(store: store));
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.text('Notebooks')));
}

void main() {
  testWidgets('shelf shows the shelf, desk and ribbon', (tester) async {
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();

    expect(find.text('Quire'), findsOneWidget);
    expect(find.text('Notebooks'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Loose pages'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Loose pages'), findsOneWidget);
    expect(find.bySemanticsLabel('New page or notebook'), findsOneWidget);
  });

  testWidgets('lamp switches to Lamplight', (tester) async {
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    BuildContext ctx() => tester.element(find.text('Notebooks'));

    expect(QuirePalette.of(ctx()).paper, QuirePalette.daylight.paper);
    await tester.tap(find.byTooltip('Switch to Lamplight'));
    await tester.pumpAndSettle();
    expect(QuirePalette.of(ctx()).paper, QuirePalette.lamplight.paper);
  });

  test('roman numerals', () {
    expect(roman(4), 'IV');
    expect(roman(12), 'XII');
    expect(roman(23), 'XXIII');
    expect(roman(58), 'LVIII');
    expect(roman(0), '');
  });

  test('spine width grows with pages; sealed spines hide their size', () {
    expect(Spine.widthFor(0), Spine.minWidth);
    expect(Spine.widthFor(Spine.fullAt), Spine.maxWidth);
    expect(Spine.widthFor(12), lessThan(Spine.widthFor(23)));
    expect(Spine.widthFor(3, sealed: true), Spine.widthFor(90, sealed: true));
  });

  group('library', () {
    Future<ProviderContainer> containerOver(NoteStore store) async {
      final c = ProviderContainer(overrides: testOverrides(store));
      c.read(libraryProvider);
      await Future<void>.delayed(Duration.zero);
      return c;
    }

    test('notebooks count their bound pages; loose excludes them', () async {
      final c = await containerOver(MemoryNoteStore(sampleItems()));
      addTearDown(c.dispose);
      final s = c.read(libraryProvider);
      expect(s.ready, isTrue);
      expect(s.notebooks.map((n) => n.title), ['Travel', 'Recipes']);
      expect(s.notebooks.first.pages, 1);
      expect(s.loose.any((p) => p.title == 'Lisbon, day 3'), isFalse);
    });

    test('blank pages are never written; titled ones are', () async {
      final store = MemoryNoteStore();
      final c = await containerOver(store);
      addTearDown(c.dispose);
      final lib = c.read(libraryProvider.notifier);

      final blank = lib.createPage();
      lib.discardIfBlank(blank);
      expect(c.read(libraryProvider).pages, isEmpty);

      final kept = lib.createPage();
      lib.savePage(kept, title: 'Shopping');
      lib.discardIfBlank(kept);
      await Future<void>.delayed(Duration.zero);
      expect(c.read(libraryProvider).page(kept)!.title, 'Shopping');
      final stored = await store.watch().first;
      expect(stored.single.data['title'], 'Shopping');
    });

    test('reading a page does not count as editing it', () async {
      final c = await containerOver(MemoryNoteStore(sampleItems()));
      addTearDown(c.dispose);
      final lib = c.read(libraryProvider.notifier);
      final page = c.read(libraryProvider).loose.last;
      lib.savePage(page.id, title: page.title, body: page.body);
      expect(c.read(libraryProvider).page(page.id)!.edited, page.edited);
    });

    test('pages round-trip through their stored form', () {
      final p = NotePage(
        id: 'x',
        title: 'T',
        body: const [
          {
            'insert': 'Hi',
            'attributes': {'bold': true},
          },
          {'insert': '\n'},
        ],
        created: DateTime(2026, 1, 2),
        edited: DateTime(2026, 1, 3),
        tags: const [TagTabData('a', TabColor.sage, 2)],
        pinned: true,
        notebookId: 'n9',
      );
      final back = NotePage.fromJson('x', p.toJson());
      expect(back.toJson(), p.toJson());
    });

    test('day labels and untitled titles', () {
      final now = DateTime(2026, 10, 8, 15);
      expect(dayLabel(DateTime(2026, 10, 8, 9), now: now), 'Today');
      expect(dayLabel(DateTime(2026, 10, 7), now: now), 'Yesterday');
      expect(dayLabel(DateTime(2026, 10, 6), now: now), '6 October');
      expect(dateTitle(DateTime(2026, 10, 8, 14, 5)), '8 October, 14:05');
    });
  });

  testWidgets('tapping a sheet on the desk opens its page', (tester) async {
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    final sheet = find.bySemanticsLabel(
      RegExp('^Birthday ideas for Mum, loose page'),
    );
    await tester.scrollUntilVisible(
      sheet,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(sheet);
    await tester.pumpAndSettle();
    expect(find.text('Birthday ideas for Mum'), findsOneWidget);
    expect(find.text('❦'), findsOneWidget);
  });

  testWidgets('opening and closing a page leaves it unedited', (tester) async {
    final container = await pumpApp(tester, MemoryNoteStore(sampleItems()));
    final before = container
        .read(libraryProvider)
        .pages
        .firstWhere((p) => p.title == 'Welcome to Quire');
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    unawaited(
      nav.push(
        MaterialPageRoute<void>(builder: (_) => PageScreen(pageId: before.id)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('❦'), findsOneWidget);
    nav.pop();
    await tester.pumpAndSettle(const Duration(seconds: 1));
    final after = container.read(libraryProvider).page(before.id)!;
    expect(after.edited, before.edited);
  });

  testWidgets('pasted formatting outside the allowed set is removed', (
    tester,
  ) async {
    final container = await pumpApp(tester, MemoryNoteStore(sampleItems()));
    final lib = container.read(libraryProvider.notifier);
    final id = lib.createPage();
    lib.savePage(
      id,
      title: 'Pasted',
      body: [
        {
          'insert': 'Hello',
          'attributes': {'bold': true, 'link': 'https://x.y', 'size': 'huge'},
        },
        {
          'insert': ' world',
          'attributes': {'color': '#FF0000'},
        },
        {
          'insert': '\n',
          'attributes': {'header': 1},
        },
      ],
    );
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    unawaited(
      nav.push(MaterialPageRoute<void>(builder: (_) => PageScreen(pageId: id))),
    );
    await tester.pumpAndSettle();
    nav.pop();
    await tester.pumpAndSettle();

    final body = container.read(libraryProvider).page(id)!.body;
    final keys = {
      for (final op in body)
        ...((op['attributes'] as Map<String, dynamic>?)?.keys ?? <String>[]),
    };
    expect(keys, {'bold'});
  });

  testWidgets('a ticked item is struck once its ink is drawn', (tester) async {
    final container = await pumpApp(tester, MemoryNoteStore(sampleItems()));
    final lib = container.read(libraryProvider.notifier);
    final id = lib.createPage();
    lib.savePage(
      id,
      title: 'List',
      body: [
        {'insert': 'Sourdough loaf'},
        {
          'insert': '\n',
          'attributes': {'list': 'unchecked'},
        },
      ],
    );
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    unawaited(
      nav.push(MaterialPageRoute<void>(builder: (_) => PageScreen(pageId: id))),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.checked == false,
      ),
    );
    // The tick and strike are drawn; the real strike lands as they end.
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 1));
    nav.pop();
    await tester.pumpAndSettle();

    final body = container.read(libraryProvider).page(id)!.body;
    expect(
      body.firstWhere((op) => op['insert'] == 'Sourdough loaf')['attributes'],
      {'strike': true},
    );
    expect(body.last['attributes'], {'list': 'checked'});
  });

  testWidgets('a 40-character notebook name renders without overflow', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: QuireTheme.daylight(),
        home: const Scaffold(
          body: Center(
            child: Spine(
              title: 'Notes from the long summer at the farmhouse',
              cloth: Cloth.navy,
              pages: 38,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('the sheet stops widening on a large screen', (tester) async {
    tester.view.physicalSize = const Size(1000, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = await pumpApp(tester, MemoryNoteStore(sampleItems()));
    final page = container.read(libraryProvider).pages.first;
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    unawaited(
      nav.push(
        MaterialPageRoute<void>(builder: (_) => PageScreen(pageId: page.id)),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(TextField).first).width, lessThan(600));
  });

  test('removing animations swaps the slide for a fade', () {
    PageTransitionsBuilder? android(ThemeData t) =>
        t.pageTransitionsTheme.builders[TargetPlatform.android];
    expect(
      android(QuireTheme.daylight()),
      isA<PredictiveBackPageTransitionsBuilder>(),
    );
    expect(
      android(QuireTheme.daylight(still: true)),
      isNot(isA<PredictiveBackPageTransitionsBuilder>()),
    );
  });
}
