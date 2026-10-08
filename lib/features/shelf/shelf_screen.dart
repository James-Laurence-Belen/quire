import 'package:flutter/material.dart';

import '../../theme/quire_palette.dart';
import '../../widgets/book_objects.dart';
import '../../widgets/shelf_parts.dart';
import '../../widgets/spine.dart';
import 'sample_shelf.dart';

/// Home: a real shelf of notebooks above a desk of loose pages
/// (docs/design/09 W1, docs/design/06 Â§2).
class ShelfScreen extends StatelessWidget {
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

  void _notYet(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Opening pages arrives with the editor.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final onDesk = sampleLoosePages.take(_deskCap).toList();

    return _Room(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          // The same lit room continues behind the bar: no seam.
          flexibleSpace: const _Room(),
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
              onPressed: () => _notYet(context),
              icon: const Icon(Icons.search),
            ),
            PopupMenuButton<String>(
              tooltip: 'More',
              icon: const Icon(Icons.more_vert),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'basket', child: Text('Basket')),
                PopupMenuItem(value: 'settings', child: Text('Settings')),
              ],
              onSelected: (_) => _notYet(context),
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
                const _Heading('Pinned', seed: 2),
                SliverToBoxAdapter(
                  child: _Shelf(
                    children: [
                      SizedBox(
                        width: 220,
                        child: DeskSheet(
                          title: samplePinned.title,
                          date: samplePinned.date,
                          pinned: true,
                          onTap: () => _notYet(context),
                        ),
                      ),
                    ],
                  ),
                ),
                _Heading('Notebooks', count: sampleNotebooks.length, seed: 3),
                SliverToBoxAdapter(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final rows = _shelfRows(box.maxWidth - 2 * (_gutter + 4));
                      return Column(
                        children: [
                          for (final row in rows)
                            _Shelf(
                              children: [
                                for (final nb in row)
                                  Spine(
                                    title: nb.title,
                                    cloth: nb.cloth,
                                    pages: nb.pages,
                                    tag: nb.tag,
                                    sealed: nb.sealed,
                                    reserveTabRoom: row.any(
                                      (n) => n.tag != null,
                                    ),
                                    onTap: () => _notYet(context),
                                  ),
                              ],
                            ),
                        ],
                      );
                    },
                  ),
                ),
                _Heading(
                  'Loose pages',
                  count: sampleLoosePages.length,
                  seed: 4,
                ),
                SliverToBoxAdapter(
                  child: Desk(
                    sheets: [
                      for (final page in onDesk)
                        (tuck) => DeskSheet(
                          title: page.title,
                          date: page.date,
                          tags: page.tags,
                          sealed: page.sealed,
                          tuck: tuck,
                          onTap: () => _notYet(context),
                        ),
                    ],
                    footer: Padding(
                      padding: EdgeInsets.fromLTRB(0, 18, 0, 120 + bottomInset),
                      child: sampleLoosePages.length > _deskCap
                          ? Align(
                              alignment: Alignment.centerLeft,
                              child: TextButton(
                                onPressed: () => _notYet(context),
                                style: TextButton.styleFrom(
                                  foregroundColor: p.ink,
                                  textStyle: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                child: Text(
                                  'All loose pages (${sampleLoosePages.length})',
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
              child: RibbonButton(onPressed: () => _notYet(context)),
            ),
          ],
        ),
      ),
    );
  }

  /// Fills each board left to right in fixed shelf order, starting a new
  /// board when the next spine would not fit.
  static List<List<SampleNotebook>> _shelfRows(double width) {
    final rows = <List<SampleNotebook>>[[]];
    var used = 0.0;
    for (final nb in sampleNotebooks) {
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

/// The room: paper by day; by Lamplight a walnut room lit from above with
/// softly darker edges. Anchored to the screen top, so the app bar's slice
/// of it matches the page's.
class _Room extends StatelessWidget {
  const _Room({this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    final screen = MediaQuery.sizeOf(context);
    final room = SizedBox(
      width: screen.width,
      height: screen.height,
      child: DecoratedBox(
        // A gradient replaces a BoxDecoration's color, so paper goes first.
        decoration: BoxDecoration(color: p.paper),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -1.2),
              radius: 1.2,
              colors: [p.glow, p.glow.withValues(alpha: 0)],
            ),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                radius: 1.05,
                colors: [p.vignette.withValues(alpha: 0), p.vignette],
                stops: const [0.62, 1],
              ),
            ),
          ),
        ),
      ),
    );
    if (child == null) {
      // A slice of the room, aligned to the screen top (for the app bar).
      return ClipRect(
        child: OverflowBox(
          alignment: Alignment.topCenter,
          maxHeight: screen.height,
          child: room,
        ),
      );
    }
    return Stack(children: [room, child!]);
  }
}

/// Items standing on one shelf board.
class _Shelf extends StatelessWidget {
  const _Shelf({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ShelfScreen._gutter + 4,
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
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: ShelfScreen._gutter - 6),
            child: ShelfBoard(),
          ),
        ],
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
