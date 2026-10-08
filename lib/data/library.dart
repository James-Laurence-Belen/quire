import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/quire_palette.dart';
import '../widgets/book_objects.dart';

// In-memory library for this session. The SQLite database (Phase 3,
// docs/technical/01-technical-blueprint.md §9) replaces it; nothing here is
// persisted yet. Seed content is SYNTHETIC SAMPLE CONTENT.

class Notebook {
  const Notebook({
    required this.id,
    required this.title,
    required this.cloth,
    required this.pages,
    this.tag,
    this.sealed = false,
  });

  final String id;
  final String title;
  final Cloth cloth;
  final int pages;
  final TagTabData? tag;
  final bool sealed;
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
  });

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
  );
}

class LibraryState {
  const LibraryState({required this.notebooks, required this.pages});

  /// Fixed shelf order: oldest first.
  final List<Notebook> notebooks;
  final List<NotePage> pages;

  List<NotePage> get pinned => pages.where((p) => p.pinned).toList();

  /// The desk: loose pages, most recently edited first.
  List<NotePage> get loose =>
      pages.where((p) => !p.pinned).toList()
        ..sort((a, b) => b.edited.compareTo(a.edited));

  NotePage? page(String id) {
    for (final p in pages) {
      if (p.id == id) return p;
    }
    return null;
  }
}

class Library extends Notifier<LibraryState> {
  var _next = 0;

  @override
  LibraryState build() => _seed(DateTime.now());

  /// Starts a blank page and returns its id.
  String createPage() {
    final now = DateTime.now();
    final page = NotePage(
      id: 'p${_next++}',
      title: '',
      body: const [
        {'insert': '\n'},
      ],
      created: now,
      edited: now,
    );
    state = LibraryState(
      notebooks: state.notebooks,
      pages: [...state.pages, page],
    );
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
    state = LibraryState(
      notebooks: state.notebooks,
      pages: [
        for (final p in state.pages)
          p.id == id
              ? p.copyWith(title: title, body: body, edited: DateTime.now())
              : p,
      ],
    );
  }

  /// A page left with no title and no words was never really started.
  void discardIfBlank(String id) {
    final page = state.page(id);
    if (page == null || !page.isBlank) return;
    state = LibraryState(
      notebooks: state.notebooks,
      pages: state.pages.where((p) => p.id != id).toList(),
    );
  }

  static LibraryState _seed(DateTime now) {
    DateTime daysAgo(int d, [int h = 9]) =>
        DateTime(now.year, now.month, now.day - d, h);
    List<Map<String, dynamic>> text(String s) => [
      {'insert': '$s\n'},
    ];

    const errands = TagTabData('errands', TabColor.ochre, 0);
    const family = TagTabData('family', TabColor.rose, 1);
    const gifts = TagTabData('gifts', TabColor.clay, 2);
    const reading = TagTabData('reading', TabColor.slateBlue, 3);
    const trips = TagTabData('trips', TabColor.sage, 4);
    const school = TagTabData('school', TabColor.lavender, 2);

    var n = 0;
    NotePage page(
      String title,
      DateTime when,
      List<Map<String, dynamic>> body, {
      List<TagTabData> tags = const [],
      bool sealed = false,
      bool pinned = false,
    }) => NotePage(
      id: 's${n++}',
      title: title,
      body: body,
      created: when,
      edited: when,
      tags: tags,
      sealed: sealed,
      pinned: pinned,
    );

    return LibraryState(
      notebooks: const [
        Notebook(
          id: 'n0',
          title: 'Travel',
          cloth: Cloth.bottleGreen,
          pages: 12,
          tag: trips,
        ),
        Notebook(
          id: 'n1',
          title: 'University',
          cloth: Cloth.navy,
          pages: 23,
          tag: school,
        ),
        Notebook(
          id: 'n2',
          title: 'Letters',
          cloth: Cloth.burgundy,
          pages: 7,
          sealed: true,
        ),
        Notebook(id: 'n3', title: 'Recipes', cloth: Cloth.tobacco, pages: 4),
        Notebook(
          id: 'n4',
          title: "Lola's stories",
          cloth: Cloth.plum,
          pages: 58,
        ),
        Notebook(id: 'n5', title: 'Sketch ideas', cloth: Cloth.slate, pages: 0),
        Notebook(id: 'n6', title: 'Poems', cloth: Cloth.moss, pages: 31),
        Notebook(id: 'n7', title: 'Work', cloth: Cloth.charcoal, pages: 9),
      ],
      pages: [
        page(
          'Things to remember',
          daysAgo(6),
          text(
            'Water the plants on Sundays.\nCall Lola every Thursday evening.',
          ),
          pinned: true,
        ),
        page(
          'Grocery list',
          now.subtract(const Duration(hours: 2)),
          [
            {
              'insert': 'Go early',
              'attributes': {'bold': true},
            },
            {'insert': ', the bread stall sells out by nine.\nSourdough loaf'},
            {
              'insert': '\n',
              'attributes': {'list': 'checked'},
            },
            {'insert': 'Pears, the speckled ones'},
            {
              'insert': '\n',
              'attributes': {'list': 'checked'},
            },
            {'insert': 'Honey from the hill farm'},
            {
              'insert': '\n',
              'attributes': {'list': 'unchecked'},
            },
            {'insert': 'Flowers for the kitchen table'},
            {
              'insert': '\n',
              'attributes': {'list': 'unchecked'},
            },
            {'insert': 'Ask about the '},
            {
              'insert': 'plum jam',
              'attributes': {'color': '#24324F'},
            },
            {'insert': ' they had in summer. '},
            {
              'insert': 'Maybe it comes back in spring.',
              'attributes': {'italic': true},
            },
            {'insert': '\n'},
          ],
          tags: [errands],
        ),
        page(
          'Birthday ideas for Mum',
          daysAgo(1, 20),
          text(
            'A scarf in the deep green she likes.\nThe cookbook from the market stall.',
          ),
          tags: [family, gifts],
        ),
        page('Dream from Tuesday', daysAgo(2), text(''), sealed: true),
        page(
          'Books to read before the year ends',
          daysAgo(7),
          text('The Remains of the Day\nPiranesi\nA Gentleman in Moscow'),
          tags: [reading],
        ),
        page(
          'Welcome to Quire',
          daysAgo(10),
          text(
            'Quire is a quiet notebook that stays on your phone.\n'
            'Drag one loose page onto another to start a notebook.\n'
            'Hold anything for more options.\n'
            'Seal what is private, but remember the password.\n'
            'Lamplight comes on in the evening.\n'
            'You can delete this page whenever you like.',
          ),
        ),
        page(
          'Ideas for the garden',
          daysAgo(13),
          text('Rosemary by the door.'),
          tags: [family],
        ),
        page(
          'Film night list',
          daysAgo(17),
          text('Spirited Away\nPaddington 2'),
        ),
        page(
          'Questions for the dentist',
          daysAgo(21),
          text('Ask about the left molar.'),
          tags: [errands],
        ),
        page('Old phone numbers', daysAgo(29), text('Tita Rose, landline')),
      ],
    );
  }
}

final libraryProvider = NotifierProvider<Library, LibraryState>(Library.new);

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
