import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/settings.dart';
import '../../data/library.dart';
import '../../data/session.dart';
import '../../theme/quire_palette.dart';
import '../../widgets/book_objects.dart';
import '../../widgets/cues.dart';
import '../../widgets/paper_route.dart';
import '../../widgets/paper_ui.dart';
import '../../widgets/room.dart';
import '../../widgets/shelf_parts.dart';
import '../../widgets/spine.dart';
import '../basket/basket_screen.dart';
import '../index/index_screen.dart';
import '../organize/actions.dart';
import '../settings/settings_screen.dart';
import 'all_loose_screen.dart';

/// Home: a real shelf of notebooks above a desk of loose pages
/// (docs/design/09 W1–W4).
class ShelfScreen extends ConsumerStatefulWidget {
  const ShelfScreen({super.key});

  static const gutter = 20.0;
  static const spineGap = 6.0;
  static const deskCap = 8;

  @override
  ConsumerState<ShelfScreen> createState() => _ShelfScreenState();
}

class _ShelfScreenState extends ConsumerState<ShelfScreen> {
  /// Pages chosen in Select mode; null when not selecting.
  Set<String>? _selected;

  /// A page is held over another page: "Release to make a notebook".
  var _overPage = false;

  bool get _selecting => _selected != null;

  /// The notebook raised off its board while it opens.
  String? _lifted;

  final _ribbon = GlobalKey();

  void _toggle(String id) => setState(() {
    final s = _selected!;
    if (!s.remove(id)) s.add(id);
    if (s.isEmpty) _selected = null;
  });

  /// Leaves Select mode and acts on the pages that were chosen.
  Future<void> _actOnChosen(
    Future<void> Function(BuildContext, WidgetRef, List<NotePage>) action,
  ) async {
    final lib = ref.read(libraryProvider);
    final pages = [
      for (final id in _selected ?? const <String>{}) ?lib.page(id),
    ];
    setState(() => _selected = null);
    await action(context, ref, pages);
  }

  Future<void> _showNew() async {
    // A new page rises from the ribbon.
    final ribbon = _ribbon.currentContext;
    final from = ribbon == null ? null : rectOf(ribbon);
    final choice = await showPaperSheet<String>(
      context,
      padded: false,
      builder: (sheet) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetAction(
            label: 'New page',
            icon: Icons.article_outlined,
            onTap: () => Navigator.of(sheet).pop('page'),
          ),
          SheetAction(
            label: 'New notebook',
            icon: Icons.menu_book_outlined,
            onTap: () => Navigator.of(sheet).pop('notebook'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (choice == 'page') newPage(context, ref, from: from);
    if (choice == 'notebook') await newNotebook(context, ref);
  }

  void _push(Widget screen) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    final library = ref.watch(libraryProvider);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final loose = library.loose;
    final onDesk = loose.take(ShelfScreen.deskCap).toList();
    final lamplight = Theme.of(context).brightness == Brightness.dark;
    final pinnedBooks = library.pinnedNotebooks;
    final pinnedPages = library.pinned;

    return PopScope(
      canPop: !_selecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _selected = null);
      },
      child: Room(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: _selecting ? _selectBar(p) : _shelfBar(p, lamplight),
          body: Stack(
            children: [
              CustomScrollView(
                slivers: [
                  if (pinnedBooks.isNotEmpty || pinnedPages.isNotEmpty) ...[
                    const _Heading('Pinned', seed: 2),
                    // Pinned pages hang on the wall, above the shelf where
                    // the pinned books stand.
                    if (pinnedPages.isNotEmpty)
                      SliverToBoxAdapter(
                        child: _PinnedWall(
                          pages: pinnedPages,
                          sheet: (page) => _sheet(page, 0, pinned: true),
                        ),
                      ),
                    if (pinnedBooks.isNotEmpty)
                      SliverToBoxAdapter(child: _pinnedShelves(pinnedBooks)),
                  ],
                  // Until the first pages arrive, say nothing rather than
                  // "0" or "empty": an empty desk on launch reads as lost
                  // notes.
                  _Heading(
                    'Notebooks',
                    count: library.ready ? library.notebooks.length : null,
                    seed: 3,
                  ),
                  SliverToBoxAdapter(child: _bookcase(library)),
                  _Heading(
                    'Loose pages',
                    count: library.ready ? loose.length : null,
                    seed: 4,
                  ),
                  SliverToBoxAdapter(
                    child: Desk(
                      sheets: [
                        for (final page in onDesk) (tuck) => _sheet(page, tuck),
                      ],
                      footer: Padding(
                        padding: EdgeInsets.fromLTRB(
                          0,
                          18,
                          0,
                          120 + bottomInset,
                        ),
                        child: onDesk.isEmpty
                            ? _EmptyNote(
                                library.ready ? 'Nothing on the desk.' : '',
                              )
                            : loose.length > ShelfScreen.deskCap
                            ? Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton(
                                  onPressed: () =>
                                      _push(const AllLooseScreen()),
                                  style: TextButton.styleFrom(
                                    foregroundColor: p.ink,
                                    minimumSize: const Size(48, 48),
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
              if (_overPage)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 24 + bottomInset,
                  child: IgnorePointer(
                    child: Center(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: p.ink,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          child: Text(
                            'Release to make a notebook',
                            style: Theme.of(
                              context,
                            ).textTheme.bodyMedium!.copyWith(color: p.paper),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              if (!_selecting)
                Positioned(
                  right: ShelfScreen.gutter,
                  bottom: 0,
                  child: RibbonButton(key: _ribbon, onPressed: _showNew),
                ),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _shelfBar(QuirePalette p, bool lamplight) => AppBar(
    backgroundColor: Colors.transparent,
    // The same lit room continues behind the bar: no seam.
    flexibleSpace: const Room(),
    titleSpacing: ShelfScreen.gutter,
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
        onPressed: () => ref.read(settingsProvider.notifier).toggleLamp(),
        icon: Icon(lamplight ? Icons.light : Icons.light_outlined),
        color: lamplight ? p.brassLit : p.brass,
      ),
      IconButton(
        tooltip: 'Index',
        onPressed: () => _push(const IndexScreen()),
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
        onSelected: (value) => switch (value) {
          'basket' => _push(const BasketScreen()),
          'settings' => _push(const SettingsScreen()),
          _ => ref.read(vaultProvider.notifier).signOut(),
        },
      ),
      const SizedBox(width: 4),
    ],
    bottom: const _ThreadUnderBar(),
  );

  /// W4: "✕  2 selected  [Make notebook]".
  PreferredSizeWidget _selectBar(QuirePalette p) {
    final n = _selected!.length;
    return AppBar(
      backgroundColor: Colors.transparent,
      flexibleSpace: const Room(),
      leading: IconButton(
        tooltip: 'Done selecting',
        icon: const Icon(Icons.close),
        onPressed: () => setState(() => _selected = null),
      ),
      title: Text('$n selected'),
      actions: [
        IconButton(
          tooltip: 'Move to…',
          icon: const Icon(Icons.arrow_forward),
          onPressed: () => _actOnChosen(movePages),
        ),
        IconButton(
          tooltip: 'Delete',
          icon: const Icon(Icons.shopping_basket_outlined),
          onPressed: () => _actOnChosen(deletePages),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: TextButton(
            onPressed: () => _actOnChosen(makeNotebook),
            style: TextButton.styleFrom(
              foregroundColor: p.ink,
              textStyle: Theme.of(context).textTheme.titleMedium,
            ),
            child: const Text('Make notebook'),
          ),
        ),
      ],
      bottom: const _ThreadUnderBar(),
    );
  }

  Widget _bookcase(LibraryState library) => _Bookcase(
    child: LayoutBuilder(
      builder: (context, box) {
        final books = library.shelved;
        final inner = box.maxWidth - 2 * _Bookcase.inset;
        if (books.isEmpty) {
          return _Shelf(
            inCase: true,
            children: [
              Expanded(
                child: _EmptyNote(
                  !library.ready
                      ? ''
                      : library.notebooks.isEmpty
                      ? 'An empty shelf, for now.'
                      : 'Every notebook is pinned.',
                ),
              ),
            ],
          );
        }
        final rows = _shelfRows(books, inner);
        return Column(
          children: [
            for (final (i, row) in rows.indexed)
              _Shelf(
                repaintAlone: true,
                inCase: true,
                first: i == 0,
                children: [
                  for (final (j, nb) in row.indexed)
                    _spine(
                      nb,
                      row.any((n) => n.tag != null),
                      lean:
                          j == row.length - 1 &&
                          row.length > 1 &&
                          _rowFree(row, inner) >
                              Spine.leanRoom(context, nb.title),
                    ),
                ],
              ),
          ],
        );
      },
    ),
  );

  /// Pinned books on free-standing boards, filled left to right and
  /// wrapping to another board like the bookcase, so none run off the
  /// screen.
  Widget _pinnedShelves(List<Notebook> books) => LayoutBuilder(
    builder: (context, box) {
      final inner = box.maxWidth - 2 * _Shelf.freeSide;
      return Column(
        children: [
          for (final row in _shelfRows(books, inner))
            _Shelf(
              repaintAlone: true,
              children: [
                for (final (j, nb) in row.indexed)
                  _spine(
                    nb,
                    row.any((n) => n.tag != null),
                    lean:
                        j == row.length - 1 &&
                        row.length > 1 &&
                        _rowFree(row, inner) >
                            Spine.leanRoom(context, nb.title),
                  ),
              ],
            ),
        ],
      );
    },
  );

  /// A spine: tap opens, hold for the menu, drop a loose page on it to
  /// add the page.
  Widget _spine(Notebook nb, bool tabRoom, {bool lean = false}) => Leaving(
    id: nb.id,
    child: DragTarget<NotePage>(
      onWillAcceptWithDetails: (d) => d.data.notebookId != nb.id,
      onAcceptWithDetails: (d) => dropOnSpine(context, ref, d.data, nb),
      builder: (context, candidates, _) => Spine(
        title: nb.title,
        cloth: nb.cloth,
        pages: nb.pages,
        tag: nb.tag,
        sealed: nb.sealed,
        pinned: nb.pinned,
        reserveTabRoom: tabRoom,
        lean: lean,
        glow: candidates.isNotEmpty,
        lifted: _lifted == nb.id,
        sewing: ref.watch(sewingProvider.select((s) => s.contains(nb.id))),
        onTap: _selecting ? null : () => _openBook(context, nb),
        onLongPress: _selecting ? null : () => notebookMenu(context, ref, nb),
      ),
    ),
  );

  /// The book rises off its board, opens out of its cloth, and settles
  /// back when the notebook is closed.
  Future<void> _openBook(BuildContext spine, Notebook nb) async {
    final box = rectOf(spine);
    // The cloth front: the bottom of the spine's box, raised as it lifts.
    final from = box == null
        ? null
        : Rect.fromLTWH(
            box.left,
            box.bottom - Spine.heightOf(spine, nb.title) - 8,
            Spine.widthFor(nb.pages, sealed: nb.sealed),
            Spine.heightOf(spine, nb.title),
          );
    await openNotebook(
      context,
      ref,
      nb,
      from: from,
      lift: () async {
        if (MediaQuery.disableAnimationsOf(context)) return;
        setState(() => _lifted = nb.id);
        await Future<void>.delayed(
          const Duration(milliseconds: 130) * timeDilation,
        );
      },
    );
    if (mounted && _lifted == nb.id) setState(() => _lifted = null);
  }

  /// A loose page: tap opens (or selects); hold for the menu; hold and
  /// move to drag it onto another page or a spine.
  Widget _sheet(NotePage page, double tuck, {bool pinned = false}) {
    final selected = _selected?.contains(page.id) ?? false;
    void hold() => pageMenu(
      context,
      ref,
      page,
      onSelect: pinned ? null : () => setState(() => _selected = {page.id}),
    );
    final sheet = Builder(
      builder: (context) => DeskSheet(
        title: page.displayTitle,
        date: dayLabel(page.edited),
        tags: page.tags,
        sealed: page.sealed,
        pinned: pinned,
        tuck: tuck,
        selected: selected,
        onTap: _selecting
            ? () => _toggle(page.id)
            : () => openPage(context, ref, page, from: rectOf(context)),
        onHold: _selecting ? null : hold,
      ),
    );
    if (_selecting) return Leaving(id: page.id, child: sheet);
    return Leaving(
      id: page.id,
      child: _DragSheet(
        page: page,
        onHold: hold,
        onOver: (over) => setState(() => _overPage = over),
        onDropPage: (dragged) => makeNotebook(context, ref, [page, dragged]),
        child: sheet,
      ),
    );
  }

  /// Board space left after a row's books stand on it.
  static double _rowFree(List<Notebook> row, double width) {
    var used = 0.0;
    for (final nb in row) {
      used += Spine.widthFor(nb.pages, sealed: nb.sealed);
    }
    return width - used - ShelfScreen.spineGap * (row.length - 1);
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
      if (rows.last.isNotEmpty && used + ShelfScreen.spineGap + w > width) {
        rows.add([]);
        used = 0;
      }
      used += (rows.last.isEmpty ? 0 : ShelfScreen.spineGap) + w;
      rows.last.add(nb);
    }
    return rows;
  }
}

/// Hold, then let go without moving: the menu. Hold, then move: drag the
/// page (docs/design/11 §11.1). Other pages are drop targets with a
/// dotted thread outline.
class _DragSheet extends ConsumerStatefulWidget {
  const _DragSheet({
    required this.page,
    required this.onHold,
    required this.onOver,
    required this.onDropPage,
    required this.child,
  });

  final NotePage page;
  final VoidCallback onHold;
  final ValueChanged<bool> onOver;
  final ValueChanged<NotePage> onDropPage;
  final Widget child;

  @override
  ConsumerState<_DragSheet> createState() => _DragSheetState();
}

class _DragSheetState extends ConsumerState<_DragSheet> {
  var _moved = 0.0;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    return LayoutBuilder(
      builder: (context, box) => DragTarget<NotePage>(
        onWillAcceptWithDetails: (d) {
          final ok = d.data.id != widget.page.id;
          if (ok) widget.onOver(true);
          return ok;
        },
        onLeave: (_) => widget.onOver(false),
        onAcceptWithDetails: (d) {
          widget.onOver(false);
          widget.onDropPage(d.data);
        },
        builder: (context, candidates, _) => LongPressDraggable<NotePage>(
          data: widget.page,
          hapticFeedbackOnStart: false,
          onDragStarted: () {
            _moved = 0;
            ref.read(hapticsProvider).light();
          },
          onDragUpdate: (d) => _moved += d.delta.distance,
          onDragEnd: (d) {
            widget.onOver(false);
            if (!d.wasAccepted && _moved < 12) widget.onHold();
          },
          // Lifted: a larger, softer shadow and a slight tilt.
          feedback: Transform.rotate(
            angle: -0.04,
            child: Material(
              type: MaterialType.transparency,
              child: Container(
                width: box.maxWidth,
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: p.shadow,
                      offset: const Offset(0, 12),
                      blurRadius: 24,
                    ),
                  ],
                ),
                child: widget.child,
              ),
            ),
          ),
          childWhenDragging: Opacity(opacity: 0.3, child: widget.child),
          child: candidates.isEmpty
              ? widget.child
              : CustomPaint(
                  foregroundPainter: _ThreadOutline(p.thread),
                  child: widget.child,
                ),
        ),
      ),
    );
  }
}

/// The drop target: a stitched outline around the sheet underneath.
class _ThreadOutline extends CustomPainter {
  _ThreadOutline(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final r = (Offset.zero & size).inflate(5);
    void dashes(Offset a, Offset b) {
      final len = (b - a).distance;
      final dir = (b - a) / len;
      for (var t = 0.0; t < len; t += 12) {
        canvas.drawLine(a + dir * t, a + dir * (t + 7).clamp(0, len), pen);
      }
    }

    dashes(r.topLeft, r.topRight);
    dashes(r.topRight, r.bottomRight);
    dashes(r.bottomRight, r.bottomLeft);
    dashes(r.bottomLeft, r.topLeft);
  }

  @override
  bool shouldRepaint(_ThreadOutline old) => old.color != color;
}

class _ThreadUnderBar extends StatelessWidget implements PreferredSizeWidget {
  const _ThreadUnderBar();

  @override
  Size get preferredSize => const Size.fromHeight(6);

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: ShelfScreen.gutter),
    child: StitchedThread(seed: 1),
  );
}

/// Items standing on one shelf board.
/// Pinned pages pinned up on the wall above the Pinned shelf. Each lies over
/// the one before it, leaving that sheet's title, date and seal in view,
/// and a row that would run off the screen starts another below, so
/// nothing has to slide sideways. Paper tops line up, so the pins make a
/// row, and each sheet hangs a touch askew from its pin.
class _PinnedWall extends StatelessWidget {
  const _PinnedWall({required this.pages, required this.sheet});

  static const width = 200.0;
  static const _rowGap = 22.0;

  final List<NotePage> pages;
  final Widget Function(NotePage page) sheet;

  /// A slight, stable tilt per page (under a degree either way).
  static double _tilt(String id) =>
      (id.codeUnits.fold(0, (a, c) => a + c) % 5 - 2) * 0.0075;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        _Shelf.freeSide,
        14,
        _Shelf.freeSide,
        26,
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          // Each row: its pages and where each one's left edge sits.
          final rows = <List<(NotePage, double)>>[[]];
          var next = 0.0;
          for (final page in pages) {
            if (rows.last.isNotEmpty && next + width > box.maxWidth) {
              rows.add([]);
              next = 0;
            }
            rows.last.add((page, next));
            next += DeskSheet.stripWidth(
              context,
              title: page.displayTitle,
              date: dayLabel(page.edited),
              sealed: page.sealed,
              width: width,
            );
          }
          final tabs = TagTabs.heightOf(context);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, row) in rows.indexed)
                Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : _rowGap),
                  child: _row(row, tabs),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _row(List<(NotePage, double)> row, double tabs) {
    final tabbed = row.any((e) => e.$1.tags.isNotEmpty);
    // Later sheets lie on top.
    return Stack(
      clipBehavior: Clip.none,
      children: [
        for (final (page, left) in row)
          Padding(
            key: ValueKey(page.id),
            padding: EdgeInsets.only(
              left: left,
              // Paper tops level, whether or not a sheet has tag tabs.
              top: tabbed && page.tags.isEmpty ? tabs : 0,
            ),
            child: Transform.rotate(
              angle: _tilt(page.id),
              alignment: Alignment.topLeft,
              child: SizedBox(width: width, child: sheet(page)),
            ),
          ),
      ],
    );
  }
}

class _Shelf extends StatelessWidget {
  const _Shelf({
    required this.children,
    this.inCase = false,
    this.repaintAlone = false,
    this.first = false,
  });

  /// Where items start on a free-standing board (the Pinned shelf).
  static const freeSide = ShelfScreen.gutter + 4;

  /// The case's top row: the top rail above it casts its own shadow.
  final bool first;

  /// Paint this row in its own layer, so scrolling doesn't repaint books.
  final bool repaintAlone;

  final List<Widget> children;

  /// Inside the bookcase: books start at the case's inner edge and the
  /// board spans between its uprights.
  final bool inCase;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    final boardInset = inCase ? 0.0 : ShelfScreen.gutter - 6;
    final side = inCase ? _Bookcase.inset - _Bookcase.side : freeSide;
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(width: ShelfScreen.spineGap),
          children[i],
        ],
      ],
    );
    final shelf = Padding(
      // Inside the case each row starts right under the board above, so
      // that board's shadow falls straight onto the case back below it.
      padding: EdgeInsets.only(bottom: inCase ? 0 : 18),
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
            // Free-standing (the Pinned shelf), its right end shows.
            child: ShelfBoard(endCap: !inCase),
          ),
          // Inside the case, the shelf above casts a shadow on the back.
          if (inCase && !first)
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
              left: side,
              right: side,
              bottom: ShelfBoard.front + ShelfBoard.depth * 0.4,
            ),
            child: row,
          ),
        ],
      ),
    );
    return repaintAlone ? RepaintBoundary(child: shelf) : shelf;
  }
}

/// The bookcase the notebooks stand in, drawn in the books' own
/// perspective (seen from slightly above and to the right; depth runs up
/// [ShelfBoard.depth] and right [ShelfBoard.slant]). Its top and outer
/// right side show; inside, the left wall runs back into shade and the
/// back sits a step deeper than the front, so the books stand in it.
class _Bookcase extends StatelessWidget {
  const _Bookcase({required this.child});

  final Widget child;

  /// Width of the uprights' and top rail's front faces.
  static const side = 9.0;

  /// From the case's outer edge to where the books start.
  static const inset = side + 10.0;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    return Padding(
      // Room above for the case's top, and to the right for its side.
      padding: const EdgeInsets.fromLTRB(
        ShelfScreen.gutter - 8,
        ShelfBoard.depth,
        ShelfScreen.gutter - 8 + ShelfBoard.slant,
        0,
      ),
      child: CustomPaint(
        painter: _CaseInside(p),
        foregroundPainter: _CaseFrame(p),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(side, side + 10, side, 0),
          child: child,
        ),
      ),
    );
  }
}

/// Behind the shelves: the case's cast shadow, its back, and the inner
/// left wall running back into the case.
class _CaseInside extends CustomPainter {
  _CaseInside(this.p);

  final QuirePalette p;

  @override
  void paint(Canvas canvas, Size size) {
    const t = _Bookcase.side;
    const s = ShelfBoard.slant;
    const d = ShelfBoard.depth;
    final w = size.width;
    final h = size.height;

    // The whole case, side included, casts its shadow on the wall.
    canvas.drawPath(
      Path()
        ..moveTo(0, 6)
        ..lineTo(w, 6)
        ..lineTo(w + s, 6 - d)
        ..lineTo(w + s, h + 6 - d)
        ..lineTo(w, h + 6)
        ..lineTo(0, h + 6)
        ..close(),
      Paint()
        ..color = p.shadow
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );

    // The back: solid board, darker high up under the top.
    final back = Rect.fromLTRB(t, t, w - t, h);
    canvas.drawRect(
      back,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.alphaBlend(
              Color.alphaBlend(p.shadow, p.shelfEdge.withValues(alpha: 0.42)),
              p.wall,
            ),
            Color.alphaBlend(p.shelfEdge.withValues(alpha: 0.24), p.wall),
          ],
        ).createShader(back),
    );

    // The top rail's shadow down the back, from right under the rail.
    final railShadow = Rect.fromLTRB(t, t, w - t, t + 44);
    canvas.drawRect(
      railShadow,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [p.shadow, p.shadow.withValues(alpha: 0)],
        ).createShader(railShadow),
    );

    // The inner left wall, seen running back: lit at its front edge,
    // falling into shade where it meets the back.
    final wall = Rect.fromLTRB(t, t, t + s, h);
    canvas.drawRect(
      wall,
      Paint()
        ..shader = LinearGradient(
          colors: [
            Color.lerp(p.shelf, p.shelfEdge, 0.35)!,
            Color.alphaBlend(p.shadow, p.shelfEdge),
          ],
        ).createShader(wall),
    );
  }

  @override
  bool shouldRepaint(_CaseInside old) => old.p != p;
}

/// In front of the shelves: the uprights' and top rail's front faces, the
/// case's top surface above them, and its outer right side.
class _CaseFrame extends CustomPainter {
  _CaseFrame(this.p);

  final QuirePalette p;

  @override
  void paint(Canvas canvas, Size size) {
    const t = _Bookcase.side;
    const s = ShelfBoard.slant;
    const d = ShelfBoard.depth;
    final w = size.width;
    final h = size.height;

    // Top surface, catching the light.
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(w, 0)
        ..lineTo(w + s, -d)
        ..lineTo(s, -d)
        ..close(),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(p.shelf, p.shelfEdge, 0.25)!,
            Color.lerp(p.shelf, Colors.white, 0.18)!,
          ],
        ).createShader(const Rect.fromLTWH(0, -d, 1, d)),
    );

    // Outer right side, turned away from the light.
    canvas.drawPath(
      Path()
        ..moveTo(w, 0)
        ..lineTo(w + s, -d)
        ..lineTo(w + s, h - d)
        ..lineTo(w, h)
        ..close(),
      Paint()..color = Color.lerp(p.shelfEdge, Colors.black, 0.15)!,
    );

    // Front faces: two uprights and the top rail, one piece of wood.
    final front = Paint()..color = p.shelf;
    canvas
      ..drawRect(Rect.fromLTWH(0, 0, t, h), front)
      ..drawRect(Rect.fromLTWH(w - t, 0, t, h), front)
      ..drawRect(Rect.fromLTWH(0, 0, w, t), front);

    // Arrises: where the top meets the front catches the light; the inner
    // edges of the frame step back into the case.
    canvas
      ..drawLine(
        const Offset(0, 0.5),
        Offset(w, 0.5),
        Paint()
          ..color = Color.lerp(p.shelf, Colors.white, 0.3)!
          ..strokeWidth = 1,
      )
      ..drawPath(
        Path()
          ..moveTo(t - 0.5, h)
          ..lineTo(t - 0.5, t - 0.5)
          ..lineTo(w - t + 0.5, t - 0.5)
          ..lineTo(w - t + 0.5, h),
        Paint()
          ..style = PaintingStyle.stroke
          ..color = p.shelfEdge.withValues(alpha: 0.7)
          ..strokeWidth = 1,
      );
  }

  @override
  bool shouldRepaint(_CaseFrame old) => old.p != p;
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
        ShelfScreen.gutter,
        26,
        ShelfScreen.gutter,
        12,
      ),
      sliver: SliverToBoxAdapter(
        child: Semantics(
          header: true,
          child: Row(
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
