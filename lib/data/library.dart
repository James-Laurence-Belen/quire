import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/quire_palette.dart';
import '../widgets/book_objects.dart';
import 'session.dart';
import 'store.dart';

class Notebook {
  const Notebook({
    required this.id,
    required this.title,
    required this.cloth,
    required this.created,
    this.pages = 0,
    this.tag,
    this.sealed = false,
  });

  factory Notebook.fromItem(StoredItem item, int pages) {
    final d = item.data;
    return Notebook(
      id: item.id,
      title: d['title'] as String? ?? '',
      cloth: Cloth.values.firstWhere(
        (c) => c.name == d['cloth'],
        orElse: () => Cloth.navy,
      ),
      created: DateTime.fromMillisecondsSinceEpoch(d['created'] as int? ?? 0),
      pages: pages,
      tag: _tagFromJson(d['tag']),
      sealed: d['sealed'] as bool? ?? false,
    );
  }

  final String id;
  final String title;
  final Cloth cloth;
  final DateTime created;

  /// How many pages are bound in it (counted, never stored).
  final int pages;
  final TagTabData? tag;
  final bool sealed;

  Map<String, dynamic> toJson() => {
    'title': title,
    'cloth': cloth.name,
    'created': created.millisecondsSinceEpoch,
    'tag': ?(tag == null ? null : _tagToJson(tag!)),
    'sealed': sealed,
  };
}

class NotePage {
  const NotePage({
    required this.id,
    required this.title,
    required this.body,
    required this.created,
    required this.edited,
    this.tags = const [],
    this.sealed = false,
    this.pinned = false,
    this.notebookId,
  });

  factory NotePage.fromJson(String id, Map<String, dynamic> d) => NotePage(
    id: id,
    title: d['title'] as String? ?? '',
    body: [
      for (final op in d['body'] as List? ?? const [])
        Map<String, dynamic>.from(op as Map),
    ],
    created: DateTime.fromMillisecondsSinceEpoch(d['created'] as int? ?? 0),
    edited: DateTime.fromMillisecondsSinceEpoch(d['edited'] as int? ?? 0),
    tags: [
      for (final t in d['tags'] as List? ?? const [])
        ?_tagFromJson(t),
    ],
    sealed: d['sealed'] as bool? ?? false,
    pinned: d['pinned'] as bool? ?? false,
    notebookId: d['notebook'] as String?,
  );

  final String id;

  /// Empty means untitled; shown as the created date and time.
  final String title;

  /// Rich text as Quill Delta operations.
  final List<Map<String, dynamic>> body;
  final DateTime created;
  final DateTime edited;
  final List<TagTabData> tags;
  final bool sealed;
  final bool pinned;

  /// The notebook it is bound in; null for a loose page.
  final String? notebookId;

  bool get isBlank =>
      title.trim().isEmpty &&
      body.every((op) => (op['insert'] as Object?).toString().trim().isEmpty);

  NotePage copyWith({
    String? title,
    List<Map<String, dynamic>>? body,
    DateTime? edited,
  }) => NotePage(
    id: id,
    title: title ?? this.title,
    body: body ?? this.body,
    created: created,
    edited: edited ?? this.edited,
    tags: tags,
    sealed: sealed,
    pinned: pinned,
    notebookId: notebookId,
  );

  Map<String, dynamic> toJson() => {
    'title': title,
    'body': body,
    'created': created.millisecondsSinceEpoch,
    'edited': edited.millisecondsSinceEpoch,
    'tags': [for (final t in tags) _tagToJson(t)],
    'sealed': sealed,
    'pinned': pinned,
    'notebook': ?notebookId,
  };

  StoredItem toItem() =>
      StoredItem(id: id, kind: 'page', updatedAt: edited, data: toJson());
}

Map<String, dynamic> _tagToJson(TagTabData t) => {
  'name': t.name,
  'color': t.color.name,
  'cut': t.cut,
};

TagTabData? _tagFromJson(Object? json) {
  if (json is! Map) return null;
  return TagTabData(
    json['name'] as String? ?? '',
    TabColor.values.firstWhere(
      (c) => c.name == json['color'],
      orElse: () => TabColor.ochre,
    ),
    json['cut'] as int? ?? 0,
  );
}

class LibraryState {
  const LibraryState({
    required this.notebooks,
    required this.pages,
    this.ready = false,
  });

  static const empty = LibraryState(notebooks: [], pages: []);

  /// Fixed shelf order: oldest first.
  final List<Notebook> notebooks;
  final List<NotePage> pages;

  /// False until the store has delivered its first snapshot.
  final bool ready;

  List<NotePage> get pinned =>
      pages.where((p) => p.pinned && p.notebookId == null).toList();

  /// The desk: loose pages, most recently edited first.
  List<NotePage> get loose =>
      pages.where((p) => !p.pinned && p.notebookId == null).toList()
        ..sort((a, b) => b.edited.compareTo(a.edited));

  NotePage? page(String id) {
    for (final p in pages) {
      if (p.id == id) return p;
    }
    return null;
  }
}

/// The person's library, kept in sync with their [NoteStore]. Edits show
/// at once and are written through; the store echoes every change back
/// (immediately, even offline), and that echo is the source of truth.
class Library extends Notifier<LibraryState> {
  NoteStore? _store;

  /// Pages started on this phone but not yet written (still blank).
  final _drafts = <String, NotePage>{};
  List<StoredItem> _items = const [];

  @override
  LibraryState build() {
    _drafts.clear();
    _items = const [];
    final store = ref.watch(noteStoreProvider);
    _store = store;
    if (store == null) return LibraryState.empty;
    final sub = store.watch().listen((items) {
      _items = items;
      state = _compose(ready: true);
    });
    ref.onDispose(sub.cancel);
    return LibraryState.empty;
  }

  LibraryState _compose({bool? ready}) {
    final pages = <NotePage>[
      for (final i in _items)
        if (i.kind == 'page') NotePage.fromJson(i.id, i.data),
    ];
    for (final draft in _drafts.values) {
      if (!pages.any((p) => p.id == draft.id)) pages.add(draft);
    }
    final notebooks = [
      for (final i in _items)
        if (i.kind == 'notebook')
          Notebook.fromItem(i, pages.where((p) => p.notebookId == i.id).length),
    ]..sort((a, b) => a.created.compareTo(b.created));
    return LibraryState(
      notebooks: notebooks,
      pages: pages,
      ready: ready ?? state.ready,
    );
  }

  /// Starts a blank page and returns its id. It is only written once it
  /// has a title or words.
  String createPage() {
    final now = DateTime.now();
    final page = NotePage(
      id: _store?.newId() ?? 'local${now.microsecondsSinceEpoch}',
      title: '',
      body: const [
        {'insert': '\n'},
      ],
      created: now,
      edited: now,
    );
    _drafts[page.id] = page;
    state = _compose();
    return page.id;
  }

  void savePage(String id, {String? title, List<Map<String, dynamic>>? body}) {
    final current = state.page(id);
    if (current == null) return;
    // Only real changes count as an edit; opening a page to read it must
    // not move it to the top of the desk.
    final sameTitle = title == null || title == current.title;
    final sameBody =
        body == null || jsonEncode(body) == jsonEncode(current.body);
    if (sameTitle && sameBody) return;
    final next = current.copyWith(
      title: title,
      body: body,
      edited: DateTime.now(),
    );
    if (next.isBlank && _drafts.containsKey(id)) {
      _drafts[id] = next;
      state = _compose();
      return;
    }
    _drafts.remove(id);
    _items = [
      for (final i in _items)
        if (i.id != id) i,
      next.toItem(),
    ];
    state = _compose();
    unawaited(_store?.put(next.toItem()));
  }

  /// A page left with no title and no words was never really started.
  void discardIfBlank(String id) {
    final page = state.page(id);
    if (page == null || !page.isBlank) return;
    final wasDraft = _drafts.remove(id) != null;
    _items = [
      for (final i in _items)
        if (i.id != id) i,
    ];
    state = _compose();
    if (!wasDraft) unawaited(_store?.remove(id));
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
          'Seal what is private, but remember the password.\n'
          'Lamplight comes on in the evening.\n'
          'You can delete this page whenever you like.\n',
    },
  ],
  created: now,
  edited: now,
);

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];
const _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

String monthName(DateTime d) => _months[d.month - 1];
String weekdayName(DateTime d) => _weekdays[d.weekday - 1];

/// "Today", "Yesterday", or "6 October".
String dayLabel(DateTime d, {DateTime? now}) {
  final today = now ?? DateTime.now();
  final a = DateTime(today.year, today.month, today.day);
  final b = DateTime(d.year, d.month, d.day);
  final diff = a.difference(b).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  return '${d.day} ${monthName(d)}';
}

/// "8 October, 14:05": the title an untitled page shows.
String dateTitle(DateTime d) =>
    '${d.day} ${monthName(d)}, ${d.hour.toString().padLeft(2, '0')}:'
    '${d.minute.toString().padLeft(2, '0')}';

/// "edited just now", "edited 2 hours ago", "edited yesterday".
String editedLabel(DateTime d, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(d);
  if (diff.inMinutes < 1) return 'edited just now';
  if (diff.inMinutes < 60) {
    return 'edited ${diff.inMinutes} min ago';
  }
  if (diff.inHours < 24) {
    return 'edited ${diff.inHours} ${diff.inHours == 1 ? 'hour' : 'hours'} ago';
  }
  final day = dayLabel(d, now: now);
  return 'edited ${day == 'Yesterday' ? 'yesterday' : day}';
}

/// Short form for the page margin: "now", "12 min", "2 h", "yesterday",
/// "17 Sep".
String editedShort(DateTime d, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(d);
  if (diff.inMinutes < 1) return 'now';
  if (diff.inMinutes < 60) return '${diff.inMinutes} min';
  if (diff.inHours < 24) return '${diff.inHours} h';
  final day = dayLabel(d, now: now);
  if (day == 'Yesterday') return 'yesterday';
  return '${d.day} ${monthName(d).substring(0, 3)}';
}
