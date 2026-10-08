import '../../theme/quire_palette.dart';
import '../../widgets/book_objects.dart';

// SYNTHETIC SAMPLE CONTENT for designing the Shelf before the database
// exists (Phase 3). Replace with real data; none of this is user content.

class SampleNotebook {
  const SampleNotebook(
    this.title,
    this.cloth,
    this.pages, {
    this.tag,
    this.sealed = false,
  });

  final String title;
  final Cloth cloth;
  final int pages;
  final TagTabData? tag;
  final bool sealed;
}

class SamplePage {
  const SamplePage(
    this.title,
    this.date, {
    this.tags = const [],
    this.sealed = false,
  });

  final String title;
  final String date;
  final List<TagTabData> tags;
  final bool sealed;
}

const _errands = TagTabData('errands', TabColor.ochre, 0);
const _family = TagTabData('family', TabColor.rose, 1);
const _gifts = TagTabData('gifts', TabColor.clay, 2);
const _reading = TagTabData('reading', TabColor.slateBlue, 3);
const _trips = TagTabData('trips', TabColor.sage, 4);
const _school = TagTabData('school', TabColor.lavender, 2);

/// Fixed shelf order: oldest first (docs/design/14 fix 1).
const sampleNotebooks = [
  SampleNotebook('Travel', Cloth.bottleGreen, 12, tag: _trips),
  SampleNotebook('University', Cloth.navy, 23, tag: _school),
  SampleNotebook('Letters', Cloth.burgundy, 7, sealed: true),
  SampleNotebook('Recipes', Cloth.tobacco, 4),
  SampleNotebook("Lola's stories", Cloth.plum, 58),
  SampleNotebook('Sketch ideas', Cloth.slate, 0),
  SampleNotebook('Poems', Cloth.moss, 31),
  SampleNotebook('Work', Cloth.charcoal, 9),
];

const samplePinned = SamplePage('Things to remember', '2 October');

/// Desk: most recently edited first.
const sampleLoosePages = [
  SamplePage('Grocery list', 'Today', tags: [_errands]),
  SamplePage('Birthday ideas for Mum', 'Yesterday', tags: [_family, _gifts]),
  SamplePage('Dream from Tuesday', '6 October', sealed: true),
  SamplePage(
    'Books to read before the year ends',
    '1 October',
    tags: [_reading],
  ),
  SamplePage('Welcome to Quire', '28 September'),
  SamplePage('Ideas for the garden', '25 September', tags: [_family]),
  SamplePage('Film night list', '21 September'),
  SamplePage('Questions for the dentist', '17 September', tags: [_errands]),
  SamplePage('Old phone numbers', '9 September'),
];
