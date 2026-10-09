import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quire/data/library.dart';
import 'package:quire/data/store.dart';
import 'package:quire/features/basket/basket_screen.dart';
import 'package:quire/features/page/page_screen.dart';
import 'package:quire/theme/quire_theme.dart';

import 'support.dart';

/// Bugs found by the quire-qa regression run, each pinned by a test.
void main() {
  Future<ProviderContainer> pumpShelf(WidgetTester tester) async {
    await tester.pumpWidget(testApp(store: MemoryNoteStore(sampleItems())));
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.text('Notebooks')));
  }

  testWidgets('Enter in a page title moves on and never breaks the title', (
    tester,
  ) async {
    final container = await pumpShelf(tester);
    final id = container.read(libraryProvider.notifier).createPage();
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    unawaited(
      nav.push(MaterialPageRoute<void>(builder: (_) => PageScreen(pageId: id))),
    );
    await tester.pumpAndSettle();

    final title = find.byType(TextField).first;
    // A plain keyboard: a hardware Enter is the "next" action, not a newline.
    expect(tester.widget<TextField>(title).keyboardType, TextInputType.text);

    await tester.enterText(title, 'Market\nday');
    await tester.pump();
    expect(tester.widget<TextField>(title).controller!.text, 'Market day');

    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    expect(tester.widget<TextField>(title).focusNode!.hasFocus, isFalse);

    nav.pop();
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(container.read(libraryProvider).page(id)!.title, 'Market day');
  });

  testWidgets('the Pin row never announces "Pinned" for an unpinned item', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpShelf(tester);
    final sheet = find.bySemanticsLabel(
      RegExp('^Birthday ideas for Mum, loose page'),
    );
    await tester.scrollUntilVisible(
      sheet,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    // Hold without moving: the item menu.
    await tester.longPress(sheet);
    await tester.pumpAndSettle();

    expect(find.text('Pin'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Pinned')), findsNothing);
    semantics.dispose();
  });

  testWidgets('Basket rows keep Restore and the menu as their own controls', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final container = ProviderContainer(
      overrides: testOverrides(MemoryNoteStore(sampleItems())),
    );
    addTearDown(container.dispose);
    container.read(libraryProvider);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    final lib = container.read(libraryProvider.notifier);
    lib.deletePage(
      container
          .read(libraryProvider)
          .pages
          .firstWhere((p) => p.title == 'Grocery list')
          .id,
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: QuireTheme.daylight(),
          home: const BasketScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Restore is its own node, not folded into the row's.
    expect(tester.getSemantics(find.text('Restore')).label, 'Restore');
    expect(find.byTooltip('More for Grocery list'), findsOneWidget);
    final row = tester.getSemantics(find.text('Grocery list')).label;
    expect(row, contains('30 days left'));
    expect(row, isNot(contains('Restore')));
    semantics.dispose();
  });
}
