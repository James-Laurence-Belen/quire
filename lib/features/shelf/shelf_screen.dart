import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/library.dart';
import '../../data/session.dart';
import '../../theme/quire_palette.dart';
import '../../widgets/book_objects.dart';
import '../../widgets/room.dart';
import '../../widgets/shelf_parts.dart';
import '../../widgets/spine.dart';
import '../page/page_screen.dart';

/// Home: a real shelf of notebooks above a desk of loose pages
/// (docs/design/09 W1, docs/design/06 §2).
class ShelfScreen extends ConsumerWidget {
  const ShelfScreen({
    super.key,
    required this.lamplight,
    required this.onToggleLamp,
  });

  final bool lamplight;
  final VoidCallback onToggleLamp;

  static const _gutter = 20.0;
  static const _spineGap = 6.0;
  static const _deskCap = 8;

  static void _say(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// False while another route is opening over the Shelf, so a quick
  /// double tap never opens a page twice.
  static bool _idle(BuildContext context) =>
      ModalRoute.of(context)?.isCurrent ?? true;

  static void _open(BuildContext context, NotePage page) {
    if (!_idle(context)) return;
    if (page.sealed) {
      _say(context, 'Opening sealed pages is coming soon.');
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => PageScreen(pageId: page.id)),
    );
  }

  static void _newPage(BuildContext context, WidgetRef ref) {
    if (!_idle(context)) return;
    final id = ref.read(libraryProvider.notifier).createPage();
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => PageScreen(pageId: id)));
  }

  /// The "New" sheet (docs/design/09 W5).
  static void _showNew(BuildContext context, WidgetRef ref) {
    if (!_idle(context)) return;
    final p = QuirePalette.of(context);
    final theme = Theme.of(context);
    showModalBottomSheet<void>(
      context: context,
      sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : null,
      backgroundColor: p.paperRaised,
      // Paper, not a Material pill: nearly square corners, and a stitched
      // thread where the drag handle would be.
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(3)),
      ),
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 14, 20, 10),
                child: StitchedThread(seed: 31),
              ),
              ListTile(
                leading: Icon(Icons.article_outlined, color: p.ink),
                title: Text('New page', style: theme.textTheme.titleMedium),
                onTap: () {
                  Navigator.of(sheet).pop();
                  _newPage(context, ref);
                },
              ),
              ListTile(
                leading: Icon(Icons.menu_book_outlined, color: p.ink),
                title: Text('New notebook', style: theme.textTheme.titleMedium),
                onTap: () {
                  Navigator.of(sheet).pop();
                  _say(context, 'New notebooks are coming soon.');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = QuirePalette.of(context);
    final library = ref.watch(libraryProvider);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final loose = library.loose;
    final onDesk = loose.take(_deskCap).toList();

    return Room(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          // The same lit room continues behind the bar: no seam.
          flexibleSpace: const Room(),
          titleSpacing: _gutter,
          title: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              WaxSeal(size: 30, semanticLabel: null),
              SizedBox(width: 10),
              Text('Quire'),
            ],
          ),
          actions: [
            IconButton(
              tooltip: lamplight ? 'Switch to Daylight' : 'Switch to Lamplight',
              onPressed: onToggleLamp,
              icon: Icon(lamplight ? Icons.light : Icons.light_outlined),
              color: lamplight ? p.brassLit : p.brass,
            ),
            IconButton(
              tooltip: 'Index',
              onPressed: () => _say(context, 'Search is coming soon.'),
              icon: const Icon(Icons.search),
            ),
            PopupMenuButton<String>(
              tooltip: 'More',
              icon: const Icon(Icons.more_vert),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'basket', child: Text('Basket')),
                PopupMenuItem(value: 'settings', child: Text('Settings')),
                PopupMenuItem(value: 'signout', child: Text('Sign out')),
              ],
              onSelected: (value) => value == 'signout'
                  ? ref.read(vaultProvider.notifier).signOut()
                  : _say(context, 'Coming soon.'),
            ),
            const SizedBox(width: 4),
          ],
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(6),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: _gutter),
              child: StitchedThread(seed: 1),
            ),
          ),
        ),
        body: Stack(
          children: [
            CustomScrollView(
              slivers: [
                if (library.pinned.isNotEmpty) ...[
                  const _Heading('Pinned', seed: 2),
                  SliverToBoxAdapter(
                    child: _Shelf(
                      children: [
                        for (final page in library.pinned.take(1))
                          SizedBox(
                            width: 220,
                            child: DeskSheet(
                              title: page.title.isEmpty
                                  ? dateTitle(page.created)
                                  : page.title,
                              date: dayLabel(page.edited),
                              pinned: true,
                              onTap: () => _open(context, page),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
                // Until the first pages arrive, say nothing rather than "0" or
                // "empty": an empty desk on launch reads as lost notes.
                _Heading(
                  'Notebooks',
                  count: library.ready ? library.notebooks.length : null,
                  seed: 3,
                ),
                SliverToBoxAdapter(
                  child: _Bookcase(
                    child: LayoutBuilder(
                      builder: (context, box) {
                        final inner = box.maxWidth - 2 * _Bookcase.inset;
                        final rows = _shelfRows(library.notebooks, inner);
                        if (library.notebooks.isEmpty) {
                          return _Shelf(
                            inCase: true,
                            last: true,
                            children: [
                              Expanded(
                                child: _EmptyNote(
                                  library.ready
                                      ? 'An empty shelf, for now.'
                                      : '',
                                ),
                              ),
                            ],
                          );
                        }
                        return Column(
                          children: [
                            for (final (i, row) in rows.indexed)
                              _Shelf(
                                repaintAlone: true,
                                inCase: true,
                                last: i == rows.length - 1,
                                children: [
                                  for (final (j, nb) in row.indexed)
                                    Spine(
                                      title: nb.title,
                                      cloth: nb.cloth,
                                      pages: nb.pages,
                                      tag: nb.tag,
                                      sealed: nb.sealed,
                                      reserveTabRoom: row.any(
                                        (n) => n.tag != null,
                                      ),
                                      lean:
                                          j == row.length - 1 &&
                                          row.length > 1 &&
                                          _rowFree(row, inner) >
                                              Spine.leanRoom(context, nb.title),
                                      onTap: () => _say(
                                        context,
                                        'Opening notebooks is coming soon.',
                                      ),
                                    ),
                                ],
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
                _Heading(
                  'Loose pages',
                  count: library.ready ? loose.length : null,
                  seed: 4,
                ),
                SliverToBoxAdapter(
                  child: Desk(
                    sheets: [
                      for (final page in onDesk)
                        (tuck) => DeskSheet(
                          title: page.title.isEmpty
                              ? dateTitle(page.created)
                              : page.title,
                          date: dayLabel(page.edited),
                          tags: page.tags,
                          sealed: page.sealed,
                          tuck: tuck,
                          onTap: () => _open(context, page),
                        ),
                    ],
                    footer: Padding(
                      padding: EdgeInsets.fromLTRB(0, 18, 0, 120 + bottomInset),
                      child: onDesk.isEmpty
                          ? _EmptyNote(
                              library.ready ? 'Nothing on the desk.' : '',
                            )
                          : loose.length > _deskCap
                          ? Align(
                              alignment: Alignment.centerLeft,
                              child: TextButton(
                                onPressed: () => _say(
                                  context,
                                  'The full list is coming soon.',
                                ),
                                style: TextButton.styleFrom(
                                  foregroundColor: p.ink,
                                  textStyle: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                child: Text(
                                  'All loose pages (${loose.length})',
                                ),
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
              ],
            ),
            Positioned(
              right: _gutter,
              bottom: 0,
              child: RibbonButton(onPressed: () => _showNew(context, ref)),
            ),
          ],
        ),
      ),
    );
  }

  /// Board space left after a row's books stand on it.
  static double _rowFree(List<Notebook> row, double width) {
    var used = 0.0;
    for (final nb in row) {
      used += Spine.widthFor(nb.pages, sealed: nb.sealed);
    }
    return width - used - _spineGap * (row.length - 1);
  }

  /// Fills each board left to right in fixed shelf order, starting a new
  /// board when the next spine would not fit.
  static List<List<Notebook>> _shelfRows(
    List<Notebook> notebooks,
    double width,
  ) {
    final rows = <List<Notebook>>[[]];
    var used = 0.0;
    for (final nb in notebooks) {
      final w = Spine.widthFor(nb.pages, sealed: nb.sealed);
      if (rows.last.isNotEmpty && used + _spineGap + w > width) {
        rows.add([]);
        used = 0;
      }
      used += (rows.last.isEmpty ? 0 : _spineGap) + w;
      rows.last.add(nb);
    }
    return rows;
  }
}

/// Items standing on one shelf board.
class _Shelf extends StatelessWidget {
  const _Shelf({
    required this.children,
    this.inCase = false,
    this.last = false,
    this.repaintAlone = false,
  });

  /// Paint this row in its own layer, so scrolling doesn't repaint books.
  final bool repaintAlone;

  final List<Widget> children;

  /// Inside the bookcase: books start at the case's inner edge and the
  /// board spans between its uprights.
  final bool inCase;

  /// The case's bottom shelf sits on the case floor, with no gap below.
  final bool last;

  @override
  Widget build(BuildContext context) {
    final shelf = _build(context);
    return repaintAlone ? RepaintBoundary(child: shelf) : shelf;
  }

  Widget _build(BuildContext context) {
    final p = QuirePalette.of(context);
    final boardInset = inCase ? 0.0 : ShelfScreen._gutter - 6;
    return Padding(
      padding: EdgeInsets.only(bottom: inCase ? (last ? 0 : 14) : 18),
      child: Stack(
        // Tag tabs rise above the row; never clip them.
        clipBehavior: Clip.none,
        children: [
          // The board sits behind the books' feet: they stand on its top
          // surface, a little back from the front edge.
          Positioned(
            left: boardInset,
            right: boardInset,
            bottom: 0,
            child: const ShelfBoard(),
          ),
          // Inside the case, the shelf above casts a shadow on the back.
          if (inCase)
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 34,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [p.shadow, p.shadow.withValues(alpha: 0)],
                    ),
                  ),
                ),
              ),
            ),
          Padding(
            padding: EdgeInsets.only(
              left: inCase
                  ? _Bookcase.inset - _Bookcase.side
                  : ShelfScreen._gutter + 4,
              right: inCase
                  ? _Bookcase.inset - _Bookcase.side
                  : ShelfScreen._gutter + 4,
              bottom: ShelfBoard.front + ShelfBoard.depth * 0.4,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0) const SizedBox(width: ShelfScreen._spineGap),
                  children[i],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The bookcase the notebooks stand in: uprights of the shelf's own wood
/// either side, and a shadowed back so the books stand forward of it.
class _Bookcase extends StatelessWidget {
  const _Bookcase({required this.child});

  final Widget child;

  /// Width of each upright.
  static const side = 9.0;

  /// From the case's outer edge to where the books start.
  static const inset = side + 10.0;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: ShelfScreen._gutter - 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          // The case's back, a step deeper than the room.
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.alphaBlend(p.shadow, p.shelfEdge.withValues(alpha: 0.42)),
              p.shelfEdge.withValues(alpha: 0.24),
            ],
          ),
          border: Border(
            left: BorderSide(color: p.shelf, width: side),
            right: BorderSide(color: p.shelfEdge, width: side),
            top: BorderSide(color: p.shelf, width: side),
          ),
          boxShadow: [
            BoxShadow(
              color: p.shadow,
              offset: const Offset(0, 6),
              blurRadius: 10,
            ),
          ],
        ),
        child: Padding(padding: const EdgeInsets.only(top: 10), child: child),
      ),
    );
  }
}

/// A plain, quiet line for an empty shelf or desk.
class _EmptyNote extends StatelessWidget {
  const _EmptyNote(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(
          context,
        ).textTheme.labelSmall!.copyWith(color: p.inkSoft, fontSize: 16),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text, {this.count, required this.seed});

  final String text;
  final int? count;
  final int seed;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    final theme = Theme.of(context);
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(
        ShelfScreen._gutter,
        26,
        ShelfScreen._gutter,
        12,
      ),
      sliver: SliverToBoxAdapter(
        child: Semantics(
          header: true,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(text, style: theme.textTheme.headlineSmall),
              if (count != null) ...[
                const SizedBox(width: 8),
                Text(
                  '$count',
                  style: theme.textTheme.labelSmall!.copyWith(color: p.inkSoft),
                ),
              ],
              const SizedBox(width: 14),
              Expanded(child: StitchedThread(seed: seed)),
            ],
          ),
        ),
      ),
    );
  }
}
