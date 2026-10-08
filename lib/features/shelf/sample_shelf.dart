import '../../theme/quire_palette.dart';
import '../../widgets/book_objects.dart';

// SYNTHETIC SAMPLE CONTENT for designing the Shelf before the database
// exists (Phase 3). Replace with real data; none of this is user content.

class SampleNotebook {
  const SampleNotebook(
    this.title,
    this.stock,
    this.pages, {
    this.tags = const [],
    this.sealed = false,
    this.pinned = false,
  });

  final String title;
  final CardStock stock;
  final int pages;
  final List<TagTabData> tags;
  final bool sealed;
  final bool pinned;
}

class SamplePage {
  const SamplePage(
    this.title,
    this.stamp, {
    this.tags = const [],
    this.sealed = false,
    this.pinned = false,
  });

  final String title;
  final String stamp;
  final List<TagTabData> tags;
  final bool sealed;
  final bool pinned;
}

const _errands = TagTabData('errands', GuideColor.manila, 0);
const _family = TagTabData('family', GuideColor.pink, 1);
const _gifts = TagTabData('gifts', GuideColor.peach, 2);
const _reading = TagTabData('reading', GuideColor.blue, 3);
const _trips = TagTabData('trips', GuideColor.green, 4);
const _school = TagTabData('school', GuideColor.lilac, 2);

const sampleNotebooks = [
  SampleNotebook('Travel', CardStock.sky, 12, tags: [_trips]),
  SampleNotebook('University', CardStock.mint, 23, tags: [_school]),
  SampleNotebook('Letters', CardStock.rose, 7, sealed: true),
  SampleNotebook('Recipes', CardStock.tangerine, 4),
  SampleNotebook('Lola\'s stories', CardStock.kraft, 58),
  SampleNotebook('Sketch ideas', CardStock.lilac, 0),
];

const samplePinned = [SamplePage('Things to remember', '2 Oct', pinned: true)];

const sampleLoosePages = [
  SamplePage('Grocery list', 'Today', tags: [_errands]),
  SamplePage('Birthday ideas for Mum', 'Yesterday', tags: [_family, _gifts]),
  SamplePage('Dream from Tuesday', '6 Oct', sealed: true),
  SamplePage('Books to read before the year ends', '1 Oct', tags: [_reading]),
  SamplePage('Welcome to Quire', '28 Sep'),
];
