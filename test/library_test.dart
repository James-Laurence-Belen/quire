import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quire/data/library.dart';
import 'package:quire/data/store.dart';
import 'package:quire/data/vault.dart';
import 'package:quire/theme/quire_palette.dart';

import 'support.dart';

/// The rules of docs/design/15 §4, against the in-memory store.
void main() {
  setUpAll(() => Vault.iterations = 1000);

  late MemoryNoteStore store;
  late ProviderContainer c;
  Library lib() => c.read(libraryProvider.notifier);
  LibraryState s() => c.read(libraryProvider);
  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 20));

  /// What the store holds, as text: what a stranger with the database
  /// (but not the person's vault) would see after it decrypts.
  Future<String> stored() async =>
      jsonEncode([for (final i in await store.watch().first) i.data]);

  setUp(() async {
    store = MemoryNoteStore(sampleItems());
    c = ProviderContainer(overrides: testOverrides(store));
    c.read(libraryProvider);
    await settle();
  });
  tearDown(() => c.dispose());

  String idOf(String title) => s().pages.firstWhere((p) => p.title == title).id;

  group('organizing', () {
    test('making a notebook binds pages with folios from 1', () async {
      final a = idOf('Grocery list');
      final b = idOf('Birthday ideas for Mum');
      final nb = lib().makeNotebook('Errands', Cloth.moss, [a, b]);
      await settle();
      final pages = s().pagesIn(nb);
      expect(pages.length, 2);
      expect(pages.map((p) => p.folio).toSet(), {1, 2});
      expect(s().notebook(nb)!.pages, 2);
      expect(s().loose.any((p) => p.id == a), isFalse);
    });

    test('folios are never reused when a page leaves', () async {
      final nb = lib().makeNotebook('N', Cloth.navy, [
        idOf('Grocery list'),
        idOf('Birthday ideas for Mum'),
      ]);
      await settle();
      final second = s().pagesIn(nb).firstWhere((p) => p.folio == 2);
      lib().moveTo([second.id], null);
      lib().moveTo([idOf('Welcome to Quire')], nb);
      await settle();
      expect(s().pagesIn(nb).map((p) => p.folio).toSet(), {1, 3});
      expect(s().page(second.id)!.folio, isNull);
    });

    test('an empty notebook stays a notebook', () async {
      final nb = lib().makeNotebook('One', Cloth.plum, [idOf('Grocery list')]);
      await settle();
      lib().moveTo([idOf('Grocery list')], null);
      await settle();
      expect(s().notebook(nb), isNotNull);
      expect(s().notebook(nb)!.pages, 0);
    });

    test('pinned items go on the top shelf', () async {
      lib().setPinned('n1', true);
      await settle();
      expect(s().pinnedNotebooks.map((n) => n.title), ['Recipes']);
      expect(s().shelved.map((n) => n.title), ['Travel']);
    });

    test('a new page in a notebook gets the next folio once written', () {
      final id = lib().createPage(notebookId: 'n0');
      expect(s().page(id)!.folio, isNull);
      lib().savePage(id, title: 'Train times');
      expect(s().page(id)!.folio, 2);
      expect(s().notebook('n0')!.nextFolio, 3);
    });
  });

  group('basket', () {
    test('delete, undo, and restore to the original notebook', () async {
      final lisbon = idOf('Lisbon, day 3');
      lib().deletePage(lisbon);
      await settle();
      expect(s().page(lisbon), isNull);
      expect(s().basket.single.title, 'Lisbon, day 3');
      lib().restore(lisbon);
      await settle();
      expect(s().page(lisbon)!.notebookId, 'n0');
    });

    test('a page whose notebook is gone is restored to the Shelf', () async {
      final lisbon = idOf('Lisbon, day 3');
      lib().deletePage(lisbon);
      lib().deleteNotebook('n0', withPages: false);
      lib().deleteForever('n0');
      lib().restore(lisbon);
      await settle();
      expect(s().page(lisbon)!.notebookId, isNull);
    });

    test('deleting a notebook can return its pages to the Shelf', () async {
      lib().deleteNotebook('n0', withPages: false);
      await settle();
      expect(s().notebook('n0'), isNull);
      expect(s().loose.any((p) => p.title == 'Lisbon, day 3'), isTrue);
    });

    test('or take them along, and bring them back with it', () async {
      lib().deleteNotebook('n0', withPages: true);
      await settle();
      expect(s().pages.any((p) => p.title == 'Lisbon, day 3'), isFalse);
      expect(s().basket.single.pages, 1);
      lib().restore('n0');
      await settle();
      expect(s().pagesIn('n0').single.title, 'Lisbon, day 3');
    });

    test('things leave the basket for good after 30 days', () async {
      lib().deletePage(idOf('Grocery list'));
      await settle();
      lib().purge(now: DateTime.now().add(const Duration(days: 29)));
      expect(s().basket, hasLength(1));
      expect(s().basket.single.daysLeft(DateTime.now()), 30);
      lib().purge(now: DateTime.now().add(const Duration(days: 31)));
      await settle();
      expect(s().basket, isEmpty);
      expect(await stored(), isNot(contains('Grocery list')));
    });

    test('empty basket removes everything in it', () async {
      lib().deletePage(idOf('Grocery list'));
      lib().deleteNotebook('n1', withPages: true);
      lib().emptyBasket();
      await settle();
      expect(s().basket, isEmpty);
    });
  });

  group('seals', () {
    test('a sealed loose page keeps its title; its words are locked', () async {
      final id = idOf('Birthday ideas for Mum');
      await lib().seal(id, 'hunter2');
      await settle();
      final page = s().page(id)!;
      expect(page.sealed, isTrue);
      expect(page.locked, isTrue);
      expect(page.title, 'Birthday ideas for Mum');
      expect(await stored(), isNot(contains('scarf')));

      expect(await lib().unlock(id, 'wrong'), isFalse);
      expect(await lib().unlock(id, 'hunter2'), isTrue);
      expect(s().page(id)!.plainText, contains('scarf'));
      lib().lock(id);
      expect(s().page(id)!.locked, isTrue);
    });

    test('editing an open sealed page keeps it sealed', () async {
      final id = idOf('Grocery list');
      await lib().seal(id, 'pw');
      await lib().unlock(id, 'pw');
      lib().savePage(
        id,
        body: [
          {'insert': 'Saffron\n'},
        ],
      );
      await settle();
      lib().lock(id);
      await settle();
      expect(await stored(), isNot(contains('Saffron')));
      await lib().unlock(id, 'pw');
      expect(s().page(id)!.plainText, contains('Saffron'));
    });

    test('a sealed notebook hides its pages, titles and all', () async {
      await lib().seal('n0', 'pw');
      await settle();
      expect(await stored(), isNot(contains('Lisbon')));
      expect(s().pagesIn('n0'), isEmpty);
      expect(s().notebook('n0')!.title, 'Travel');

      await lib().unlock('n0', 'pw');
      expect(s().pagesIn('n0').single.title, 'Lisbon, day 3');
    });

    test('change password and remove seal, only while open', () async {
      await lib().seal('n0', 'old');
      await lib().unlock('n0', 'old');
      await lib().changePassword('n0', 'new');
      lib().lock('n0');
      expect(await lib().unlock('n0', 'old'), isFalse);
      expect(await lib().unlock('n0', 'new'), isTrue);
      await lib().removeSeal('n0');
      await settle();
      expect(s().notebook('n0')!.sealed, isFalse);
      expect(await stored(), contains('Lisbon'));
    });

    test('a sealed page moved into a notebook loses its seal', () async {
      final id = idOf('Grocery list');
      await lib().seal(id, 'pw');
      await lib().unlock(id, 'pw');
      lib().moveTo([id], 'n1');
      await settle();
      final page = s().page(id)!;
      expect(page.sealed, isFalse);
      expect(page.notebookId, 'n1');
      expect(page.plainText, contains('Sourdough'));
    });

    test('a page leaving a sealed notebook arrives unsealed', () async {
      await lib().seal('n0', 'pw');
      await lib().unlock('n0', 'pw');
      final lisbon = s().pagesIn('n0').single.id;
      lib().moveTo([lisbon], null);
      await settle();
      lib().lockAll();
      expect(s().loose.any((p) => p.id == lisbon && !p.locked), isTrue);
    });
  });

  group('deleting without the password', () {
    test('a closed sealed page goes to the Basket still sealed', () async {
      final id = idOf('Birthday ideas for Mum');
      await lib().seal(id, 'pw');
      await settle();
      lib().deletePage(id);
      await settle();
      expect(s().page(id), isNull);
      final entry = s().basket.single;
      expect(entry.title, 'Birthday ideas for Mum');
      expect(entry.sealed, isTrue);
      expect(await stored(), isNot(contains('scarf')));

      // Restoring it still asks: without the seal open, nothing happens.
      lib().restore(id);
      await settle();
      expect(s().page(id), isNull);
      await lib().unlock(id, 'pw');
      lib().restore(id);
      await settle();
      expect(s().page(id)!.plainText, contains('scarf'));
    });

    test('undo brings a closed sealed page straight back', () async {
      final id = idOf('Birthday ideas for Mum');
      await lib().seal(id, 'pw');
      await settle();
      final before = s().page(id)!;
      lib().deletePage(id);
      lib().putBack(pages: [before]);
      await settle();
      expect(s().page(id)!.locked, isTrue);
      expect(s().basket, isEmpty);
    });

    test(
      'a closed sealed notebook goes with its pages, nothing left behind',
      () async {
        await lib().seal('n0', 'pw');
        await settle();
        lib().deleteNotebook('n0', withPages: true);
        await settle();
        expect(s().notebook('n0'), isNull);
        expect(s().pages.where((p) => p.notebookId == 'n0'), isEmpty);
        expect(s().basket.single.pages, 1);
        expect(await stored(), isNot(contains('Lisbon')));

        lib().deleteForever('n0');
        await settle();
        final left = await store.watch().first;
        expect(
          left.where((i) => i.id == 'n0' || i.data['notebook'] == 'n0'),
          isEmpty,
        );
      },
    );

    test('a deleted sealed notebook comes back whole with undo', () async {
      await lib().seal('n0', 'pw');
      await settle();
      final book = s().notebook('n0')!;
      final pages = [
        for (final p in s().pages)
          if (p.notebookId == 'n0') p,
      ];
      lib().deleteNotebook('n0', withPages: true);
      lib().putBack(notebook: book, pages: pages);
      await settle();
      expect(s().notebook('n0'), isNotNull);
      await lib().unlock('n0', 'pw');
      expect(s().pagesIn('n0').single.title, 'Lisbon, day 3');
    });

    test(
      "returning a closed sealed notebook's pages needs the seal open",
      () async {
        await lib().seal('n0', 'pw');
        await settle();
        expect(
          () => lib().deleteNotebook('n0', withPages: false),
          throwsStateError,
        );
        await lib().unlock('n0', 'pw');
        lib().deleteNotebook('n0', withPages: false);
        await settle();
        expect(s().loose.any((p) => p.title == 'Lisbon, day 3'), isTrue);
      },
    );

    test(
      'an open sealed page deleted then resealed can still be undone',
      () async {
        final id = idOf('Grocery list');
        await lib().seal(id, 'pw');
        await lib().unlock(id, 'pw');
        final open = s().page(id)!;
        lib().deletePage(id);
        lib().lock(id);
        await settle();
        lib().putBack(pages: [open]);
        await settle();
        expect(s().page(id), isNotNull);
        expect(s().basket, isEmpty);
        await lib().unlock(id, 'pw');
        expect(s().page(id)!.plainText, contains('Sourdough'));
      },
    );
  });

  group('index', () {
    test('finds titles, words and tags', () {
      expect(
        searchLibrary(s(), 'scarf').pages.single.title,
        'Birthday ideas for Mum',
      );
      expect(searchLibrary(s(), 'grocery').pages.single.title, 'Grocery list');
      expect(searchLibrary(s(), 'trav').notebooks.single.title, 'Travel');
      expect(
        searchLibrary(s(), '', tag: 'errands').pages.single.title,
        'Grocery list',
      );
    });

    test(
      'sealed pages match by title only; sealed notebooks not at all',
      () async {
        final id = idOf('Birthday ideas for Mum');
        await lib().seal(id, 'pw');
        await lib().seal('n0', 'pw');
        await settle();
        expect(searchLibrary(s(), 'scarf').pages, isEmpty);
        expect(searchLibrary(s(), 'birthday').pages.single.id, id);
        await lib().unlock('n0', 'pw');
        expect(searchLibrary(s(), 'lisbon').pages, isEmpty);
      },
    );
  });
}
