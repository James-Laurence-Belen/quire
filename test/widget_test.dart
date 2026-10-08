import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quire/data/library.dart';
import 'package:quire/features/page/page_screen.dart';
import 'package:quire/app/quire_app.dart';
import 'package:quire/theme/quire_palette.dart';
import 'package:quire/theme/quire_theme.dart';
import 'package:quire/widgets/book_objects.dart';
import 'package:quire/widgets/spine.dart';

void main() {
  testWidgets('shelf shows the shelf, desk and ribbon', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: QuireApp()));

    expect(find.text('Quire'), findsOneWidget);
    expect(find.text('Notebooks'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Loose pages'), 300);
    expect(find.text('Loose pages'), findsOneWidget);
    expect(find.bySemanticsLabel('New page or notebook'), findsOneWidget);
  });

  testWidgets('lamp switches to Lamplight', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: QuireApp()));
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
    test('a page left blank is discarded; a titled one stays', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final lib = c.read(libraryProvider.notifier);
      final before = c.read(libraryProvider).pages.length;

      final blank = lib.createPage();
      lib.discardIfBlank(blank);
      expect(c.read(libraryProvider).pages.length, before);

      final kept = lib.createPage();
      lib.savePage(kept, title: 'Shopping');
      lib.discardIfBlank(kept);
      expect(c.read(libraryProvider).page(kept)!.title, 'Shopping');
      expect(c.read(libraryProvider).loose.first.id, kept);
    });

    test('reading a page does not count as editing it', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final lib = c.read(libraryProvider.notifier);
      final page = c.read(libraryProvider).loose.last;
      lib.savePage(page.id, title: page.title, body: page.body);
      expect(c.read(libraryProvider).page(page.id)!.edited, page.edited);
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
    await tester.pumpWidget(const ProviderScope(child: QuireApp()));
    await tester.scrollUntilVisible(
      find.bySemanticsLabel(RegExp('^Birthday ideas for Mum, loose page')),
      300,
    );
    await tester.tap(
      find.bySemanticsLabel(RegExp('^Birthday ideas for Mum, loose page')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Birthday ideas for Mum'), findsOneWidget);
    expect(find.text('❦'), findsOneWidget);
  });

  testWidgets('opening and closing a page leaves it unedited', (tester) async {
    late ProviderContainer container;
    await tester.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (context, ref, _) {
            container = ProviderScope.containerOf(context);
            return const QuireApp();
          },
        ),
      ),
    );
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
    late ProviderContainer container;
    await tester.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (context, ref, _) {
            container = ProviderScope.containerOf(context);
            return const QuireApp();
          },
        ),
      ),
    );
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
}
