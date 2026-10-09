import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'vault.dart';

/// One saved thing (a page or a notebook), as plain data on the phone.
class StoredItem {
  const StoredItem({
    required this.id,
    required this.kind,
    required this.updatedAt,
    required this.data,
  });

  final String id;

  /// 'page' or 'notebook'.
  final String kind;
  final DateTime updatedAt;
  final Map<String, dynamic> data;
}

/// Where the library is kept. The app reads and writes through this, never
/// through Firestore directly, so tests can use [MemoryNoteStore].
abstract class NoteStore {
  /// Every item, re-emitted whenever anything changes (including this
  /// phone's own writes, immediately, even offline).
  Stream<List<StoredItem>> watch();
  Future<void> put(StoredItem item);
  Future<void> remove(String id);
  String newId();
}

/// The online store: `users/{uid}/items/{id}` in Firestore. Each document
/// is only `{v, blob}`: everything about the item, even whether it is a
/// page or a notebook and when it changed, is inside the sealed blob, so
/// nothing is readable without the person's vault. Firestore's offline
/// cache keeps everything working without a connection and uploads when
/// one returns.
class FirestoreNoteStore implements NoteStore {
  FirestoreNoteStore({required this.uid, required this.vault});

  final String uid;
  final Vault vault;

  CollectionReference<Map<String, dynamic>> get _items => FirebaseFirestore
      .instance
      .collection('users')
      .doc(uid)
      .collection('items');

  @override
  String newId() => _items.doc().id;

  @override
  Stream<List<StoredItem>> watch() => _items.snapshots().asyncMap((snap) async {
    final items = <StoredItem>[];
    for (final doc in snap.docs) {
      final item = await openDocument(vault, doc.id, doc.data());
      if (item == null) continue;
      items.add(item);
      // Written before the metadata was sealed too: seal it now.
      if (doc.data()['v'] != documentVersion) unawaited(_upgrade(item));
    }
    return items;
  });

  @override
  Future<void> put(StoredItem item) async =>
      _items.doc(item.id).set(await sealDocument(vault, item));

  @override
  Future<void> remove(String id) => _items.doc(id).delete();

  /// Rewrites an old-shape document in the sealed shape, but only if it is
  /// still old: a save that landed meanwhile is never overwritten. Needs a
  /// connection; offline it waits for a later snapshot.
  Future<void> _upgrade(StoredItem item) async {
    final sealed = await sealDocument(vault, item);
    final ref = _items.doc(item.id);
    try {
      await FirebaseFirestore.instance.runTransaction((tx) async {
        final now = await tx.get(ref);
        if (now.exists && now.data()?['v'] != documentVersion) {
          tx.set(ref, sealed);
        }
      });
    } on FirebaseException {
      // Offline or contended: the next snapshot tries again.
    }
  }
}

/// The stored shape's version: 2 seals the kind and time with the data.
const documentVersion = 2;

/// An item as Firestore stores it: a version and one sealed blob.
Future<Map<String, dynamic>> sealDocument(Vault vault, StoredItem item) async =>
    {
      'v': documentVersion,
      'blob': await vault.seal({
        'kind': item.kind,
        'updatedAt': item.updatedAt.millisecondsSinceEpoch,
        'data': item.data,
      }),
    };

/// Reads a stored document, either shape. Null if it won't open (damaged,
/// or sealed with another key): such documents are skipped, never deleted.
Future<StoredItem?> openDocument(
  Vault vault,
  String id,
  Map<String, dynamic> doc,
) async {
  final blob = doc['blob'];
  if (blob is! String) return null;
  try {
    final opened = await vault.open(blob);
    // Version 1 kept the kind and time beside the blob, in the clear.
    final sealedMeta = doc['v'] == documentVersion;
    final meta = sealedMeta ? opened : doc;
    return StoredItem(
      id: id,
      kind: meta['kind'] as String? ?? 'page',
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        meta['updatedAt'] as int? ?? 0,
      ),
      data: sealedMeta
          ? Map<String, dynamic>.from(opened['data'] as Map)
          : opened,
    );
  } catch (_) {
    return null;
  }
}

/// Plain in-memory store: tests, and nothing else.
class MemoryNoteStore implements NoteStore {
  MemoryNoteStore([Iterable<StoredItem> seed = const []]) {
    for (final item in seed) {
      _items[item.id] = item;
    }
  }

  final _items = <String, StoredItem>{};
  final _changes = StreamController<List<StoredItem>>.broadcast();
  var _next = 0;

  @override
  Stream<List<StoredItem>> watch() async* {
    yield _items.values.toList();
    yield* _changes.stream;
  }

  @override
  Future<void> put(StoredItem item) async {
    _items[item.id] = item;
    _changes.add(_items.values.toList());
  }

  @override
  Future<void> remove(String id) async {
    _items.remove(id);
    _changes.add(_items.values.toList());
  }

  @override
  String newId() => 'm${_next++}';
}
