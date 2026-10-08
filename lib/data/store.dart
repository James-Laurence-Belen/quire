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
/// holds only a version, a kind, an update time and the sealed data; the
/// content is unreadable without the person's vault. Firestore's offline
/// cache keeps everything working without a connection and uploads when
/// one returns.
class FirestoreNoteStore implements NoteStore {
  FirestoreNoteStore({
    required this.uid,
    required this.vault,
    FirebaseFirestore? firestore,
  }) : _db = firestore ?? FirebaseFirestore.instance;

  final String uid;
  final Vault vault;
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _items =>
      _db.collection('users').doc(uid).collection('items');

  @override
  String newId() => _items.doc().id;

  @override
  Stream<List<StoredItem>> watch() => _items.snapshots().asyncMap((snap) async {
    final items = <StoredItem>[];
    for (final doc in snap.docs) {
      final d = doc.data();
      final blob = d['blob'];
      if (blob is! String) continue;
      try {
        items.add(
          StoredItem(
            id: doc.id,
            kind: d['kind'] as String? ?? 'page',
            updatedAt: DateTime.fromMillisecondsSinceEpoch(
              d['updatedAt'] as int? ?? 0,
            ),
            data: await vault.open(blob),
          ),
        );
      } catch (_) {
        // A document that won't open (damaged, or sealed with another
        // key) is skipped, never deleted.
      }
    }
    return items;
  });

  @override
  Future<void> put(StoredItem item) async {
    await _items.doc(item.id).set({
      'v': 1,
      'kind': item.kind,
      'updatedAt': item.updatedAt.millisecondsSinceEpoch,
      'blob': await vault.seal(item.data),
    });
  }

  @override
  Future<void> remove(String id) => _items.doc(id).delete();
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
