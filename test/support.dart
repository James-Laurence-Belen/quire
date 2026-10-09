import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:quire/app/quire_app.dart';
import 'package:quire/app/settings.dart';
import 'package:quire/data/library.dart';
import 'package:quire/data/session.dart';
import 'package:quire/data/store.dart';
import 'package:quire/theme/quire_palette.dart';
import 'package:quire/widgets/book_objects.dart';

/// A signed-in, unlocked session without Firebase.
class UnlockedVault extends VaultController {
  @override
  VaultState build() =>
      const VaultState(VaultStatus.unlocked, uid: 'test-user');
}

List<Override> testOverrides(NoteStore store) => [
  // Keep the default palette deterministic when tests run at night.
  clockProvider.overrideWithValue(() => DateTime(2026, 1, 1, 12)),
  vaultProvider.overrideWith(UnlockedVault.new),
  noteStoreProvider.overrideWithValue(store),
];

/// The app, signed in, over [store] (default: the sample library).
Widget testApp({NoteStore? store}) => ProviderScope(
  overrides: testOverrides(store ?? MemoryNoteStore(sampleItems())),
  child: const QuireApp(),
);

// SYNTHETIC SAMPLE CONTENT for tests.
List<StoredItem> sampleItems([DateTime? at]) {
  final now = at ?? DateTime.now();
  DateTime daysAgo(int d) => DateTime(now.year, now.month, now.day - d, 9);
  List<Map<String, dynamic>> text(String s) => [
    {'insert': '$s\n'},
  ];
  const errands = TagTabData('errands', TabColor.ochre, 0);
  const family = TagTabData('family', TabColor.rose, 1);
  const gifts = TagTabData('gifts', TabColor.clay, 2);
  const trips = TagTabData('trips', TabColor.sage, 4);

  var n = 0;
  var folio = 1;
  StoredItem page(
    String title,
    DateTime when,
    List<Map<String, dynamic>> body, {
    List<TagTabData> tags = const [],
    bool pinned = false,
    String? notebook,
  }) => pageItem(
    NotePage(
      id: 's${n++}',
      title: title,
      body: body,
      created: when,
      edited: when,
      tags: tags,
      pinned: pinned,
      notebookId: notebook,
      folio: notebook == null ? null : folio++,
    ),
  );

  StoredItem notebook(
    String id,
    String title,
    Cloth cloth,
    int age, {
    TagTabData? tag,
  }) => StoredItem(
    id: id,
    kind: 'notebook',
    updatedAt: daysAgo(age),
    data: Notebook(
      id: id,
      title: title,
      cloth: cloth,
      created: daysAgo(age),
      tags: [?tag],
      nextFolio: 2,
    ).toJson(),
  );

  return [
    notebook('n0', 'Travel', Cloth.bottleGreen, 40, tag: trips),
    notebook('n1', 'Recipes', Cloth.tobacco, 30),
    page(
      'Lisbon, day 3',
      daysAgo(3),
      text('Trams up the hill.'),
      notebook: 'n0',
    ),
    page(
      'Things to remember',
      daysAgo(6),
      text('Water the plants.'),
      pinned: true,
    ),
    page(
      'Grocery list',
      now.subtract(const Duration(hours: 2)),
      [
        {'insert': 'Sourdough loaf'},
        {
          'insert': '\n',
          'attributes': {'list': 'checked'},
        },
        {'insert': 'Honey\n'},
      ],
      tags: [errands],
    ),
    page(
      'Birthday ideas for Mum',
      daysAgo(1),
      text('A scarf in deep green.'),
      tags: [family, gifts],
    ),
    page('Welcome to Quire', daysAgo(10), text('Quire is a quiet notebook.')),
  ];
}

StoredItem pageItem(NotePage p) =>
    StoredItem(id: p.id, kind: 'page', updatedAt: p.edited, data: p.toJson());
