import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/quire_palette.dart';
import '../widgets/book_objects.dart';
import 'models.dart';
import 'session.dart';
import 'store.dart';
import 'vault.dart';

export 'models.dart';

class LibraryState {
  const LibraryState({
    this.notebooks = const [],
    this.pages = const [],
    this.basket = const [],
    this.open = const {},
    this.ready = false,
  });

  static const empty = LibraryState();

  /// Notebooks in use, in fixed shelf order: oldest first.
  final List<Notebook> notebooks;

  /// Pages in use (not in the Basket). Pages of a sealed notebook that
  /// hasn't been opened are here as locked placeholders.
  final List<NotePage> pages;

  /// Newest first.
  final List<BasketEntry> basket;

  /// Seals opened with their password, until they reseal.
  final Set<String> open;

  /// False until the store has delivered its first snapshot.
  final bool ready;

  Notebook? notebook(String? id) {
    if (id == null) return null;
    for (final n in notebooks) {
      if (n.id == id) return n;
    }
    return null;
  }

  NotePage? page(String id) {
    for (final p in pages) {
      if (p.id == id) return p;
    }
    return null;
  }

  bool isOpen(String id) => open.contains(id);

  /// The top shelf: pinned loose pages.
  List<NotePage> get pinned =>
      pages.where((p) => p.pinned && p.notebookId == null).toList()
        ..sort((a, b) => b.edited.compareTo(a.edited));

  /// The top shelf: pinned notebooks, in shelf order.
  List<Notebook> get pinnedNotebooks =>
      notebooks.where((n) => n.pinned).toList();

  /// The bookcase: notebooks that aren't pinned.
  List<Notebook> get shelved => notebooks.where((n) => !n.pinned).toList();

  /// The desk: loose pages, most recently edited first.
  List<NotePage> get loose =>
      pages.where((p) => !p.pinned && p.notebookId == null).toList()
        ..sort((a, b) => b.edited.compareTo(a.edited));

  /// A notebook's contents: pinned first, then most recently edited.
  List<NotePage> pagesIn(String notebookId) =>
      pages.where((p) => p.notebookId == notebookId && !p.locked).toList()
        ..sort((a, b) {
          if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
          return b.edited.compareTo(a.edited);
        });

  /// Every tag in use, by name.
  List<TagTabData> get tags {
    final byName = <String, TagTabData>{};
    for (final t in [
      for (final n in notebooks) ...n.tags,
      for (final p in pages) ...p.tags,
    ]) {
      byName.putIfAbsent(t.name, () => t);
    }
    return byName.values.toList()..sort((a, b) => a.name.compareTo(b.name));
  }
}

class SearchResults {
  const SearchResults(this.notebooks, this.pages);

  static const none = SearchResults([], []);

  final List<Notebook> notebooks;
  final List<NotePage> pages;
}

/// The Index. Matches titles, tags and the words of pages. Sealed loose
/// pages match by title and tags only; nothing inside a sealed notebook
/// matches, not even page titles (they are its contents).
SearchResults searchLibrary(LibraryState s, String query, {String? tag}) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty && tag == null) return SearchResults.none;
  bool tagHit(List<TagTabData> tags) => tag != null
      ? tags.any((t) => t.name == tag)
      : tags.any((t) => t.name.toLowerCase().contains(q));
  bool hit(String text) => q.isNotEmpty && text.toLowerCase().contains(q);

  final notebooks = [
    for (final n in s.notebooks)
      if (tag != null ? tagHit(n.tags) : hit(n.title) || tagHit(n.tags)) n,
  ];
  final pages = <NotePage>[];
  for (final p in s.pages) {
    if (s.notebook(p.notebookId)?.sealed ?? false) continue;
    if (p.locked && !p.sealed) continue;
    final match = tag != null
        ? tagHit(p.tags)
        : hit(p.displayTitle) ||
              tagHit(p.tags) ||
              (!p.sealed && hit(p.plainText));
    if (match) pages.add(p);
  }
  pages.sort((a, b) => b.edited.compareTo(a.edited));
  return SearchResults(notebooks, pages);
}

/// The person's library, kept in sync with their [NoteStore]. Changes
/// show at once (an overlay) and are written through; the store echoes
/// each write back, and the echo replaces the overlay.
///
/// Seals: a sealed loose page keeps its title and tags readable and its
/// words in a box locked with its own password. A sealed notebook's pages
/// are locked whole with the notebook's password. A password opens a seal
/// until [lock] (leaving, screen off, switching apps).
class Library extends Notifier<LibraryState> {
  NoteStore? _store;
  List<StoredItem> _items = const [];

  /// Pages started on this phone but not yet written (still blank).
  final _drafts = <String, NotePage>{};
  final _pageOverlay = <String, NotePage>{};
  final _bookOverlay = <String, Notebook>{};

  /// The write each overlay waits for.
  final _revs = <String, String>{};

  /// Removed here, not yet gone from the store's echo.
  final _gone = <String>{};

  /// Opened seals.
  final _keys = <String, Vault>{};

  /// Seals closing: shown closed at once, their keys kept until queued
  /// saves are encrypted, so the last words typed are never lost.
  final _closing = <String>{};

  bool _isOpen(String id) => _keys.containsKey(id) && !_closing.contains(id);

  /// Opened boxes: ciphertext to its contents, and the seal that owns it.
  final _plain = <String, Map<String, dynamic>>{};
  final _boxOwner = <String, String>{};

  /// Writes per item, in order.
  final _chains = <String, Future<void>>{};

  /// Stored data of locked pages changed here (their place only), until
  /// the store echoes it.
  final _patched = <String, Map<String, dynamic>>{};

  Map<String, NotePage> _pagesById = const {};
  Map<String, Notebook> _booksById = const {};
  var _ready = false;
  var _rev = 0;

  @override
  LibraryState build() {
    _items = const [];
    _ready = false;
    _drafts.clear();
    _pageOverlay.clear();
    _bookOverlay.clear();
    _revs.clear();
    _keys.clear();
    _closing.clear();
    _plain.clear();
    _boxOwner.clear();
    _patched.clear();
    _gone.clear();
    _chains.clear();
    final store = ref.watch(noteStoreProvider);
    _store = store;
    if (store == null) return LibraryState.empty;
    var purged = false;
    final sub = store.watch().listen((items) {
      _items = items;
      for (final i in items) {
        final want = _revs[i.id];
        if (want != null && i.data['rev'] == want) {
          _revs.remove(i.id);
          _pageOverlay.remove(i.id);
          _bookOverlay.remove(i.id);
          _patched.remove(i.id);
        }
      }
      _gone.removeWhere((id) => !items.any((i) => i.id == id));
      _ready = true;
      state = _compose();
      unawaited(_openBoxes());
      if (!purged) {
        purged = true;
        purge();
      }
    });
    ref.onDispose(sub.cancel);
    return LibraryState.empty;
  }

  LibraryState _compose() {
    final pages = <String, NotePage>{};
    final books = <String, Notebook>{};
    for (final i in _items) {
      if (_gone.contains(i.id)) continue;
      if (i.kind == 'notebook') {
        books[i.id] = Notebook.fromJson(i.id, i.data);
      } else {
        pages[i.id] = _decodePage(i);
      }
    }
    pages.addAll(_pageOverlay);
    books.addAll(_bookOverlay);
    for (final d in _drafts.values) {
      pages.putIfAbsent(d.id, () => d);
    }
    // Whatever this phone still holds in the clear, a closed seal shows
    // only what it shows to anyone.
    for (final p in pages.values.toList()) {
      if (p.locked) continue;
      final book = books[p.notebookId];
      if (book != null && book.sealed && !_isOpen(book.id)) {
        pages[p.id] = NotePage(
          id: p.id,
          title: '',
          body: const [],
          created: DateTime(0),
          edited: DateTime(0),
          notebookId: p.notebookId,
          locked: true,
          deleted: p.deleted,
          from: p.from,
          withNotebook: p.withNotebook,
        );
      } else if (p.sealed && !_isOpen(p.id)) {
        pages[p.id] = p.copyWith(body: const [], locked: true);
      }
    }
    _pagesById = pages;
    _booksById = books;

    final live = [
      for (final p in pages.values)
        if (p.deleted == null) p,
    ];
    final counts = <String, int>{};
    for (final p in live) {
      final n = p.notebookId;
      if (n != null) counts[n] = (counts[n] ?? 0) + 1;
    }
    final notebooks = [
      for (final n in books.values)
        if (n.deleted == null) n.copyWith(pages: counts[n.id] ?? 0),
    ]..sort((a, b) => a.created.compareTo(b.created));

    final basket = <BasketEntry>[
      for (final n in books.values)
        if (n.deleted != null)
          BasketEntry(
            id: n.id,
            isNotebook: true,
            title: n.title,
            deleted: n.deleted!,
            sealed: n.sealed,
            keyId: n.sealed ? n.id : null,
            pages: pages.values.where((p) => p.withNotebook == n.id).length,
          ),
      for (final p in pages.values)
        if (p.deleted != null && p.withNotebook == null)
          BasketEntry(
            id: p.id,
            isNotebook: false,
            title: p.locked && !p.sealed
                ? 'A page from a sealed notebook'
                : p.displayTitle,
            deleted: p.deleted!,
            sealed: p.sealed || p.locked,
            keyId: p.sealed
                ? p.id
                : p.locked
                ? p.notebookId
                : null,
          ),
    ]..sort((a, b) => b.deleted.compareTo(a.deleted));

    return LibraryState(
      notebooks: notebooks,
      pages: live,
      basket: basket,
      open: {
        for (final id in _keys.keys)
          if (!_closing.contains(id)) id,
      },
      ready: _ready,
    );
  }

  NotePage _decodePage(StoredItem i) {
    final d = i.data;
    final box = d['box'];
    if (box is! String) return NotePage.fromJson(i.id, d);
    final opened = _plain[box];
    if (d['seal'] != null) {
      final page = NotePage.fromJson(i.id, d);
      return opened == null
          ? page.copyWith(locked: true)
          : page.copyWith(body: NotePage.fromJson(i.id, opened).body);
    }
    // A page of a sealed notebook: only its place is outside the box.
    final outer = <String, dynamic>{
      for (final k in const ['notebook', 'deleted', 'from', 'with'])
        if (d[k] != null) k: d[k],
    };
    if (opened == null) {
      return NotePage.fromJson(i.id, outer).copyWith(locked: true);
    }
    return NotePage.fromJson(i.id, {
      ...opened,
      'deleted': null,
      'from': null,
      'with': null,
      ...outer,
    });
  }

  /// Opens every box whose seal is open.
  Future<void> _openBoxes() async {
    var changed = false;
    for (final i in _items) {
      final box = i.data['box'];
      if (box is! String || _plain.containsKey(box)) continue;
      final keyId = i.data['seal'] != null
          ? i.id
          : i.data['notebook'] as String?;
      final key = _keys[keyId];
      if (key == null) continue;
      try {
        _plain[box] = await key.open(box);
        _boxOwner[box] = keyId!;
        changed = true;
      } on Exception {
        // Damaged or sealed with another password: leave it locked.
      }
    }
    if (changed) state = _compose();
  }

  String _nextRev() => '${DateTime.now().microsecondsSinceEpoch}.${_rev++}';

  void _writePage(NotePage page) {
    _drafts.remove(page.id);
    _patched.remove(page.id);
    _pageOverlay[page.id] = page;
    _write(page.id, 'page', () => _encodePage(page));
  }

  /// Whether [page]'s contents can't be written now: it is locked, or its
  /// seal (its own or its notebook's) has closed since it was read.
  bool _shut(NotePage page) {
    if (page.locked) return true;
    final book = _booksById[page.notebookId];
    if (book != null && book.sealed) return !_keys.containsKey(book.id);
    return page.seal != null && !_keys.containsKey(page.id);
  }

  /// Moves a locked page in or out of the Basket without its password:
  /// only its place, which is outside its box, changes.
  void _writeLocked(
    NotePage page, {
    required DateTime? deleted,
    required String? from,
    required String? withNotebook,
  }) {
    final stored =
        _patched[page.id] ??
        _items.where((i) => i.id == page.id).firstOrNull?.data;
    // Locked pages only ever come from the store; never write a page
    // whose sealed contents aren't in hand.
    if (stored == null) return;
    final data = {...stored}..remove('rev');
    void place(String key, Object? value) =>
        value == null ? data.remove(key) : data[key] = value;
    place('deleted', deleted?.millisecondsSinceEpoch);
    place('from', from);
    place('with', withNotebook);
    _patched[page.id] = data;
    _pageOverlay[page.id] = page.copyWith(
      deleted: () => deleted,
      from: () => from,
      withNotebook: () => withNotebook,
    );
    _write(page.id, 'page', () async => Map.of(data));
  }

  void _writeNotebook(Notebook notebook) {
    _bookOverlay[notebook.id] = notebook;
    final data = notebook.toJson();
    _write(notebook.id, 'notebook', () async => data);
  }

  /// Shows the overlaid change at once, then queues its encoding and
  /// upload; the store's echo of [_revs]' revision retires the overlay.
  void _write(
    String id,
    String kind,
    Future<Map<String, dynamic>> Function() encode,
  ) {
    _gone.remove(id);
    final rev = _nextRev();
    _revs[id] = rev;
    state = _compose();
    _chain(id, () async {
      final data = await encode();
      data['rev'] = rev;
      unawaited(
        _store?.put(
          StoredItem(id: id, kind: kind, updatedAt: DateTime.now(), data: data),
        ),
      );
    });
  }

  void _chain(String id, Future<void> Function() step) {
    _chains[id] = (_chains[id] ?? Future<void>.value()).then((_) => step());
  }

  /// Waits for queued writes (their encryption) to finish.
  Future<void> _flush() => Future.wait(_chains.values.toList());

  Future<Map<String, dynamic>> _encodePage(NotePage page) async {
    final json = page.toJson();
    final book = _booksById[page.notebookId];
    if (book != null && book.sealed) {
      final key = _keys[book.id];
      if (key == null) throw StateError('Notebook ${book.id} is sealed');
      final box = await key.seal(json);
      _plain[box] = json;
      _boxOwner[box] = book.id;
      return {
        'notebook': book.id,
        'box': box,
        'deleted': ?json['deleted'],
        'from': ?json['from'],
        'with': ?json['with'],
      };
    }
    if (page.seal != null) {
      final key = _keys[page.id];
      if (key == null) throw StateError('Page ${page.id} is sealed');
      final inner = <String, dynamic>{'body': page.body};
      final box = await key.seal(inner);
      _plain[box] = inner;
      _boxOwner[box] = page.id;
      return {...json..remove('body'), 'box': box};
    }
    return json;
  }

  void _remove(String id) {
    _gone.add(id);
    _pageOverlay.remove(id);
    _bookOverlay.remove(id);
    _revs.remove(id);
    final wasDraft = _drafts.remove(id) != null;
    state = _compose();
    // After any write still queued for it, or that write would bring it
    // back.
    if (!wasDraft) _chain(id, () async => unawaited(_store?.remove(id)));
  }

  /// Starts a blank page (loose, or in [notebookId]) and returns its id.
  /// It is only written once it has a title or words.
  String createPage({String? notebookId}) {
    final now = DateTime.now();
    final page = NotePage(
      id: _store?.newId() ?? 'local${now.microsecondsSinceEpoch}',
      title: '',
      body: const [
        {'insert': '\n'},
      ],
      created: now,
      edited: now,
      notebookId: notebookId,
    );
    _drafts[page.id] = page;
    state = _compose();
    return page.id;
  }

  void savePage(String id, {String? title, List<Map<String, dynamic>>? body}) {
    final current = state.page(id);
    if (current == null || current.locked) return;
    // Only real changes count as an edit; opening a page to read it must
    // not move it to the top of the desk.
    final sameTitle = title == null || title == current.title;
    final sameBody =
        body == null || jsonEncode(body) == jsonEncode(current.body);
    if (sameTitle && sameBody) return;
    var next = current.copyWith(
      title: title,
      body: body,
      edited: DateTime.now(),
    );
    if (_drafts.containsKey(id)) {
      if (next.isBlank) {
        _drafts[id] = next;
        state = _compose();
        return;
      }
      final book = next.notebookId;
      if (book != null) next = _bindFolio(next, book);
    }
    _writePage(next);
  }

  /// A page left with no title and no words was never really started.
  void discardIfBlank(String id) {
    final page = state.page(id);
    if (page == null || !page.isBlank || page.locked) return;
    _remove(id);
  }

  /// Gives [page] the next folio of [notebookId].
  NotePage _bindFolio(NotePage page, String notebookId) {
    final book = _booksById[notebookId];
    if (book == null) return page.copyWith(folio: () => null);
    final folio = book.nextFolio;
    _writeNotebook(book.copyWith(nextFolio: folio + 1));
    return page.copyWith(notebookId: () => notebookId, folio: () => folio);
  }

  /// Moves pages into [notebookId], or to the Shelf when null. A sealed
  /// loose page entering a notebook loses its seal; a page leaving a
  /// sealed notebook arrives unsealed. Both need the seal open first.
  void moveTo(Iterable<String> pageIds, String? notebookId) {
    final pages = <NotePage>[
      for (final id in pageIds)
        if (_pagesById[id] case final p? when !p.locked) p,
    ]..sort((a, b) => a.created.compareTo(b.created));
    for (var page in pages) {
      if (page.notebookId == notebookId) continue;
      final losesSeal = page.sealed && notebookId != null;
      page = page.copyWith(
        notebookId: () => notebookId,
        folio: () => null,
        seal: losesSeal ? () => null : null,
      );
      if (notebookId != null) page = _bindFolio(page, notebookId);
      _writePage(page);
      if (losesSeal) {
        final id = page.id;
        unawaited(_flush().then((_) => _keys.remove(id)));
      }
    }
  }

  String createNotebook(String title, Cloth cloth) {
    final now = DateTime.now();
    final book = Notebook(
      id: _store?.newId() ?? 'local${now.microsecondsSinceEpoch}',
      title: title.trim(),
      cloth: cloth,
      created: now,
    );
    _writeNotebook(book);
    return book.id;
  }

  /// Binds [pageIds] into a new notebook.
  String makeNotebook(String title, Cloth cloth, Iterable<String> pageIds) {
    final id = createNotebook(title, cloth);
    moveTo(pageIds, id);
    return id;
  }

  void editNotebook(String id, {String? title, Cloth? cloth}) {
    final book = _booksById[id];
    if (book == null) return;
    _writeNotebook(
      book.copyWith(title: title?.trim(), cloth: cloth, edited: DateTime.now()),
    );
  }

  void setPinned(String id, bool pinned) {
    if (_booksById[id] case final book?) {
      _writeNotebook(book.copyWith(pinned: pinned));
    } else if (_pagesById[id] case final page? when !page.locked) {
      _writePage(page.copyWith(pinned: pinned));
    }
  }

  void setTags(String id, List<TagTabData> tags) {
    if (_booksById[id] case final book?) {
      _writeNotebook(book.copyWith(tags: tags));
    } else if (_pagesById[id] case final page? when !page.locked) {
      _writePage(page.copyWith(tags: tags));
    }
  }

  /// A new tag: the next tab position along the edge, so neighbouring
  /// tags start in different columns.
  TagTabData newTag(String name, TabColor color) =>
      TagTabData(name.trim(), color, state.tags.length % 5);

  /// Moves a page to the Basket.
  void deletePage(String id) {
    final page = _pagesById[id];
    if (page == null) return;
    if (_drafts.containsKey(id)) return _remove(id);
    if (_shut(page)) {
      return _writeLocked(
        page,
        deleted: DateTime.now(),
        from: page.notebookId,
        withNotebook: null,
      );
    }
    _writePage(
      page.copyWith(deleted: () => DateTime.now(), from: () => page.notebookId),
    );
  }

  /// Moves a notebook to the Basket. Its pages either return to the
  /// Shelf or go with it. Going with it needs no password, even sealed;
  /// returning them unseals them, so a sealed notebook must be open.
  void deleteNotebook(String id, {required bool withPages}) {
    final book = _booksById[id];
    if (book == null) return;
    final pages = [
      for (final p in _pagesById.values)
        if (p.notebookId == id && p.deleted == null) p,
    ];
    final now = DateTime.now();
    if (withPages) {
      for (final p in pages) {
        if (_shut(p)) {
          _writeLocked(p, deleted: now, from: id, withNotebook: id);
        } else {
          _writePage(
            p.copyWith(
              deleted: () => now,
              from: () => id,
              withNotebook: () => id,
            ),
          );
        }
      }
    } else {
      if (pages.any(_shut)) {
        throw StateError('Open the seal to return its pages to the Shelf');
      }
      moveTo([for (final p in pages) p.id], null);
    }
    _writeNotebook(book.copyWith(deleted: () => now));
  }

  /// Back where it was: a page to its notebook (or the Shelf if that is
  /// gone), a notebook with the pages that went with it.
  void restore(String id) {
    if (_booksById[id] case final book?) {
      _writeNotebook(book.copyWith(deleted: () => null));
      for (final p in _pagesById.values.toList()) {
        if (p.withNotebook != id) continue;
        if (_shut(p)) {
          _writeLocked(p, deleted: null, from: null, withNotebook: null);
        } else {
          _writePage(
            p.copyWith(
              deleted: () => null,
              from: () => null,
              withNotebook: () => null,
            ),
          );
        }
      }
      return;
    }
    final page = _pagesById[id];
    if (page == null || page.locked) return;
    final home = _booksById[page.from];
    final back = home != null && home.deleted == null;
    _writePage(
      page.copyWith(
        deleted: () => null,
        from: () => null,
        withNotebook: () => null,
        notebookId: () => back ? home.id : null,
        folio: () => back ? page.folio : null,
      ),
    );
  }

  /// Gone for good: no password needed (it was given to delete it).
  void deleteForever(String id) {
    if (_booksById.containsKey(id)) {
      for (final p in _pagesById.values.toList()) {
        if (p.withNotebook == id) _remove(p.id);
      }
    }
    _remove(id);
  }

  void emptyBasket() {
    for (final e in state.basket) {
      deleteForever(e.id);
    }
  }

  /// Removes what has been in the Basket for 30 days.
  void purge({DateTime? now}) {
    final at = now ?? DateTime.now();
    for (final e in state.basket) {
      if (e.daysLeft(at) == 0) deleteForever(e.id);
    }
  }

  /// Undo: writes earlier copies back exactly as they were (folios and
  /// all).
  void putBack({Notebook? notebook, Iterable<NotePage> pages = const []}) {
    if (notebook != null) _writeNotebook(notebook);
    for (final p in pages) {
      if (_shut(p)) {
        _writeLocked(
          p,
          deleted: p.deleted,
          from: p.from,
          withNotebook: p.withNotebook,
        );
      } else {
        _writePage(p);
      }
    }
  }

  /// Seals a loose page or a notebook with [password], then closes it.
  Future<void> seal(String id, String password) async {
    final (vault, record) = await Vault.create(password);
    _keys[id] = vault;
    if (_booksById[id] case final book?) {
      _writeNotebook(book.copyWith(seal: () => record));
      for (final p in _pagesById.values.toList()) {
        if (p.notebookId == id && !p.locked) _writePage(p);
      }
    } else if (_pagesById[id] case final page? when !page.locked) {
      _writePage(page.copyWith(seal: () => record));
    }
    await _flush();
    lock(id);
  }

  /// Whether a password record exists for [id] (a sealed notebook
  /// deleted forever leaves its pages with none).
  bool hasSeal(String id) =>
      _booksById[id]?.seal != null || _pagesById[id]?.seal != null;

  /// Opens a seal. False if the password isn't it.
  Future<bool> unlock(String id, String password) async {
    final record = _booksById[id]?.seal ?? _pagesById[id]?.seal;
    if (record == null) return true;
    try {
      _keys[id] = await Vault.unlock(record, password);
      _closing.remove(id);
    } on WrongPassphrase {
      return false;
    }
    await _openBoxes();
    state = _compose();
    return true;
  }

  /// Reseals: forgets the password's key and every opened box under it.
  void lock(String id) {
    if (!_keys.containsKey(id) || !_closing.add(id)) return;
    state = _compose();
    unawaited(
      _flush().then((_) {
        if (!_closing.remove(id)) return;
        _keys.remove(id);
        _boxOwner.removeWhere((box, owner) {
          if (owner != id) return false;
          _plain.remove(box);
          return true;
        });
        state = _compose();
      }),
    );
  }

  /// Reseals everything (screen off, switching apps).
  void lockAll() {
    for (final id in _keys.keys.toList()) {
      lock(id);
    }
  }

  /// Only while open.
  Future<void> changePassword(String id, String password) async {
    final vault = _isOpen(id) ? _keys[id] : null;
    if (vault == null) return;
    final record = await vault.wrapWith(password);
    if (_booksById[id] case final book?) {
      _writeNotebook(book.copyWith(seal: () => record));
    } else if (_pagesById[id] case final page?) {
      _writePage(page.copyWith(seal: () => record));
    }
    await _flush();
  }

  /// Only while open.
  Future<void> removeSeal(String id) async {
    if (!_isOpen(id)) return;
    if (_booksById[id] case final book?) {
      _writeNotebook(book.copyWith(seal: () => null));
      for (final p in _pagesById.values.toList()) {
        if (p.notebookId == id && !p.locked) _writePage(p);
      }
    } else if (_pagesById[id] case final page?) {
      _writePage(page.copyWith(seal: () => null));
    }
    await _flush();
    _keys.remove(id);
    state = _compose();
  }
}

final libraryProvider = NotifierProvider<Library, LibraryState>(Library.new);

/// The first page every new notebook owner finds on their desk.
NotePage welcomePage(String id, DateTime now) => NotePage(
  id: id,
  title: 'Welcome to Quire',
  body: const [
    {
      'insert':
          'Quire is a quiet notebook. Your pages are encrypted on this phone '
          'before they are saved online, so only your passphrase can open '
          'them.\n'
          'Drag one loose page onto another to start a notebook.\n'
          'Hold anything for more options.\n'
          "Seal what's private, but remember the password.\n"
          'Lamplight comes on in the evening.\n'
          'You can delete this page whenever you like.\n',
    },
  ],
  created: now,
  edited: now,
);
