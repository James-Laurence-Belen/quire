import '../theme/quire_palette.dart';
import '../widgets/book_objects.dart';
import 'vault.dart';

/// A notebook on the shelf. Its pages point to it; it never lists them.
class Notebook {
  const Notebook({
    required this.id,
    required this.title,
    required this.cloth,
    required this.created,
    DateTime? edited,
    this.pages = 0,
    this.tags = const [],
    this.pinned = false,
    this.seal,
    this.deleted,
    this.nextFolio = 1,
  }) : edited = edited ?? created;

  factory Notebook.fromJson(String id, Map<String, dynamic> d, int pages) {
    final created = _date(d['created']);
    return Notebook(
      id: id,
      title: d['title'] as String? ?? '',
      cloth: Cloth.values.firstWhere(
        (c) => c.name == d['cloth'],
        orElse: () => Cloth.navy,
      ),
      created: created,
      edited: d['edited'] == null ? created : _date(d['edited']),
      pages: pages,
      tags: _tagsFromJson(d['tags'] ?? (d['tag'] == null ? null : [d['tag']])),
      pinned: d['pinned'] as bool? ?? false,
      seal: _sealFromJson(d['seal']),
      deleted: d['deleted'] == null ? null : _date(d['deleted']),
      nextFolio: d['nextFolio'] as int? ?? 1,
    );
  }

  static const maxTitle = 40;

  final String id;
  final String title;
  final Cloth cloth;
  final DateTime created;
  final DateTime edited;

  /// How many pages are bound in it (counted, never stored).
  final int pages;
  final List<TagTabData> tags;
  final bool pinned;

  /// The password record when sealed.
  final KeyRecord? seal;

  /// When it went into the Basket; null while on the shelf.
  final DateTime? deleted;

  /// The folio the next page bound here receives. Folios are never
  /// reused, so gaps stay when pages leave.
  final int nextFolio;

  bool get sealed => seal != null;

  /// The tab a spine shows.
  TagTabData? get tag => tags.isEmpty ? null : tags.first;

  Notebook copyWith({
    String? title,
    Cloth? cloth,
    DateTime? edited,
    int? pages,
    List<TagTabData>? tags,
    bool? pinned,
    KeyRecord? Function()? seal,
    DateTime? Function()? deleted,
    int? nextFolio,
  }) => Notebook(
    id: id,
    title: title ?? this.title,
    cloth: cloth ?? this.cloth,
    created: created,
    edited: edited ?? this.edited,
    pages: pages ?? this.pages,
    tags: tags ?? this.tags,
    pinned: pinned ?? this.pinned,
    seal: seal == null ? this.seal : seal(),
    deleted: deleted == null ? this.deleted : deleted(),
    nextFolio: nextFolio ?? this.nextFolio,
  );

  Map<String, dynamic> toJson() => {
    'title': title,
    'cloth': cloth.name,
    'created': created.millisecondsSinceEpoch,
    'edited': edited.millisecondsSinceEpoch,
    'tags': [for (final t in tags) tagToJson(t)],
    'pinned': pinned,
    'seal': ?seal?.toJson(),
    'deleted': ?deleted?.millisecondsSinceEpoch,
    'nextFolio': nextFolio,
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
    this.pinned = false,
    this.notebookId,
    this.folio,
    this.seal,
    this.locked = false,
    this.deleted,
    this.from,
    this.withNotebook,
  });

  factory NotePage.fromJson(String id, Map<String, dynamic> d) => NotePage(
    id: id,
    title: d['title'] as String? ?? '',
    body: [
      for (final op in d['body'] as List? ?? const [])
        Map<String, dynamic>.from(op as Map),
    ],
    created: _date(d['created']),
    edited: _date(d['edited']),
    tags: _tagsFromJson(d['tags']),
    pinned: d['pinned'] as bool? ?? false,
    notebookId: d['notebook'] as String?,
    folio: d['folio'] as int?,
    seal: _sealFromJson(d['seal']),
    deleted: d['deleted'] == null ? null : _date(d['deleted']),
    from: d['from'] as String?,
    withNotebook: d['with'] as String?,
  );

  static const maxTitle = 120;

  final String id;

  /// Empty means untitled; shown as the created date and time.
  final String title;

  /// Rich text as Quill Delta operations.
  final List<Map<String, dynamic>> body;
  final DateTime created;
  final DateTime edited;
  final List<TagTabData> tags;
  final bool pinned;

  /// The notebook it is bound in; null for a loose page.
  final String? notebookId;

  /// Its number in its notebook, kept for life.
  final int? folio;

  /// The password record of a sealed loose page.
  final KeyRecord? seal;

  /// Its content isn't available: it is sealed (or inside a sealed
  /// notebook) and hasn't been opened with the password.
  final bool locked;

  /// When it went into the Basket; null while in use.
  final DateTime? deleted;

  /// The notebook it was in when deleted, to restore it there.
  final String? from;

  /// Set when it went into the Basket together with its notebook.
  final String? withNotebook;

  bool get sealed => seal != null;

  String get displayTitle => title.isEmpty ? dateTitle(created) : title;

  bool get isBlank =>
      title.trim().isEmpty &&
      body.every((op) => (op['insert'] as Object?).toString().trim().isEmpty);

  /// The words of the page, without formatting: what search reads.
  String get plainText => [
    for (final op in body)
      if (op['insert'] is String) op['insert'] as String,
  ].join();

  NotePage copyWith({
    String? title,
    List<Map<String, dynamic>>? body,
    DateTime? edited,
    List<TagTabData>? tags,
    bool? pinned,
    String? Function()? notebookId,
    int? Function()? folio,
    KeyRecord? Function()? seal,
    bool? locked,
    DateTime? Function()? deleted,
    String? Function()? from,
    String? Function()? withNotebook,
  }) => NotePage(
    id: id,
    title: title ?? this.title,
    body: body ?? this.body,
    created: created,
    edited: edited ?? this.edited,
    tags: tags ?? this.tags,
    pinned: pinned ?? this.pinned,
    notebookId: notebookId == null ? this.notebookId : notebookId(),
    folio: folio == null ? this.folio : folio(),
    seal: seal == null ? this.seal : seal(),
    locked: locked ?? this.locked,
    deleted: deleted == null ? this.deleted : deleted(),
    from: from == null ? this.from : from(),
    withNotebook: withNotebook == null ? this.withNotebook : withNotebook(),
  );

  Map<String, dynamic> toJson() => {
    'title': title,
    'body': body,
    'created': created.millisecondsSinceEpoch,
    'edited': edited.millisecondsSinceEpoch,
    'tags': [for (final t in tags) tagToJson(t)],
    'pinned': pinned,
    'notebook': ?notebookId,
    'folio': ?folio,
    'seal': ?seal?.toJson(),
    'deleted': ?deleted?.millisecondsSinceEpoch,
    'from': ?from,
    'with': ?withNotebook,
  };
}

/// Something in the Basket, ready to show without its password.
class BasketEntry {
  const BasketEntry({
    required this.id,
    required this.isNotebook,
    required this.title,
    required this.deleted,
    this.sealed = false,
    this.keyId,
    this.pages = 0,
  });

  final String id;
  final bool isNotebook;
  final String title;
  final DateTime deleted;
  final bool sealed;

  /// Whose password restores it: the item itself, or the sealed notebook
  /// a page was in.
  final String? keyId;

  /// For a notebook: the pages that went with it.
  final int pages;

  static const keepDays = 30;

  int daysLeft(DateTime now) {
    final left = deleted
        .add(const Duration(days: keepDays))
        .difference(now)
        .inHours;
    return (left / 24).ceil().clamp(0, keepDays);
  }
}

Map<String, dynamic> tagToJson(TagTabData t) => {
  'name': t.name,
  'color': t.color.name,
  'cut': t.cut,
};

List<TagTabData> _tagsFromJson(Object? json) => [
  if (json is List)
    for (final t in json)
      if (t is Map)
        TagTabData(
          t['name'] as String? ?? '',
          TabColor.values.firstWhere(
            (c) => c.name == t['color'],
            orElse: () => TabColor.ochre,
          ),
          t['cut'] as int? ?? 0,
        ),
];

KeyRecord? _sealFromJson(Object? json) =>
    json is Map ? KeyRecord.fromJson(Map<String, dynamic>.from(json)) : null;

DateTime _date(Object? ms) =>
    DateTime.fromMillisecondsSinceEpoch(ms is int ? ms : 0);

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
