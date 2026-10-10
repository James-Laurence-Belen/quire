import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/library.dart';
import '../../theme/quire_palette.dart';
import '../../theme/quire_theme.dart';
import '../../widgets/book_objects.dart';
import '../../widgets/cues.dart';
import '../../widgets/paper_route.dart';
import '../../widgets/room.dart';
import '../../widgets/shelf_parts.dart';
import '../organize/actions.dart';

/// A notebook opened: its name and count, then a table of contents with
/// folio numbers, pinned pages first (docs/design/09 W6). A sealed
/// notebook reseals when this screen is left.
class NotebookScreen extends ConsumerStatefulWidget {
  const NotebookScreen({super.key, required this.notebookId});

  final String notebookId;

  @override
  ConsumerState<NotebookScreen> createState() => _NotebookScreenState();
}

class _NotebookScreenState extends ConsumerState<NotebookScreen> {
  late final Library _library;
  var _leaving = false;

  @override
  void initState() {
    super.initState();
    // Read now: ref can't be used in dispose, where the seal closes.
    _library = ref.read(libraryProvider.notifier);
  }

  @override
  void dispose() {
    // After this frame: changing the library while the tree is being
    // torn down would be dropped.
    final library = _library;
    final id = widget.notebookId;
    Future.microtask(() => library.lock(id));
    super.dispose();
  }

  /// Gone, deleted, or resealed (screen off): back to the Shelf.
  void _leave() {
    if (_leaving) return;
    _leaving = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    final theme = Theme.of(context);
    final library = ref.watch(libraryProvider);
    final book = library.notebook(widget.notebookId);
    if (book == null || (book.sealed && !library.isOpen(book.id))) {
      _leave();
      return const Room();
    }
    final pages = library.pagesIn(book.id);
    final pinnedCount = pages.where((p) => p.pinned).length;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Room(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          flexibleSpace: const Room(),
          actions: [
            IconButton(
              tooltip: 'Notebook menu',
              icon: const Icon(Icons.more_vert),
              onPressed: () => notebookMenu(context, ref, book, inside: true),
            ),
            const SizedBox(width: 4),
          ],
        ),
        body: Stack(
          children: [
            CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // A strip of its cloth: this is the book.
                            Container(
                              width: 10,
                              height: 56,
                              margin: const EdgeInsets.only(right: 14, top: 2),
                              decoration: BoxDecoration(
                                color: book.cloth.of(p),
                                borderRadius: BorderRadius.circular(1.5),
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Semantics(
                                    header: true,
                                    child: Text(
                                      book.title,
                                      style: theme.textTheme.headlineSmall,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    pages.isEmpty
                                        ? 'No pages yet'
                                        : '${roman(pages.length)} · '
                                              '${pages.length} '
                                              '${pages.length == 1 ? 'page' : 'pages'}',
                                    style: theme.textTheme.labelSmall!.copyWith(
                                      color: p.inkSoft,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (book.sealed) const WaxSeal(size: 30),
                          ],
                        ),
                        if (book.tags.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [for (final t in book.tags) TagTab(t)],
                          ),
                        ],
                        const SizedBox(height: 16),
                        const StitchedThread(seed: 61),
                      ],
                    ),
                  ),
                ),
                if (pages.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 36, 20, 0),
                      child: Text(
                        'Pull the ribbon to write the first page.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelSmall!.copyWith(
                          color: p.inkSoft,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                SliverList.builder(
                  itemCount: pages.length,
                  itemBuilder: (context, i) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Leaving(
                        id: pages[i].id,
                        child: Builder(
                          builder: (row) => _ContentsRow(
                            page: pages[i],
                            onTap: () => openPage(
                              context,
                              ref,
                              pages[i],
                              from: rectOf(row),
                            ),
                            onHold: () => pageMenu(context, ref, pages[i]),
                          ),
                        ),
                      ),
                      if (i == pinnedCount - 1 && pinnedCount < pages.length)
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20),
                          child: StitchedThread(seed: 67),
                        ),
                    ],
                  ),
                ),
                SliverToBoxAdapter(child: SizedBox(height: 130 + bottomInset)),
              ],
            ),
            Positioned(
              right: 20,
              bottom: 0,
              child: Builder(
                builder: (ribbon) => RibbonButton(
                  onPressed: () => newPage(
                    context,
                    ref,
                    notebookId: book.id,
                    from: rectOf(ribbon),
                  ),
                  label: 'New page in ${book.title}',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One line of the table of contents: folio, title, a dotted leader, and
/// the day it was last written in.
class _ContentsRow extends StatelessWidget {
  const _ContentsRow({
    required this.page,
    required this.onTap,
    required this.onHold,
  });

  final NotePage page;
  final VoidCallback onTap;
  final VoidCallback onHold;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    final theme = Theme.of(context);
    final date = dayLabel(page.edited);
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: [
        page.displayTitle,
        if (page.folio != null) 'folio ${page.folio}',
        if (page.pinned) 'pinned',
        'edited $date',
        if (page.tags.isNotEmpty)
          'tagged ${page.tags.map((t) => t.name).join(', ')}',
      ].join(', '),
      child: InkWell(
        onTap: onTap,
        onLongPress: onHold,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SizedBox(
                  width: 52,
                  child: Row(
                    children: [
                      if (page.pinned)
                        const Padding(
                          padding: EdgeInsets.only(right: 4),
                          child: Paperclip(height: 22),
                        ),
                      Flexible(
                        child: Text(
                          page.folio == null ? '' : 'f.${page.folio}',
                          style: QuireTheme.caslon(
                            14,
                            italic: true,
                          ).copyWith(color: p.inkSoft),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _TitleAndLeader(
                    title: page.displayTitle,
                    style: theme.textTheme.titleMedium!,
                    dots: p.thread,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  date,
                  style: theme.textTheme.labelSmall!.copyWith(color: p.inkSoft),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The title, then dot leaders from the end of its last line to the
/// date, as in a printed table of contents.
class _TitleAndLeader extends StatelessWidget {
  const _TitleAndLeader({
    required this.title,
    required this.style,
    required this.dots,
  });

  final String title;
  final TextStyle style;
  final Color dots;

  static const _minLeader = 24.0;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final text = TextPainter(
          text: TextSpan(text: title, style: style),
          textScaler: scaler,
          textDirection: direction,
        )..layout(maxWidth: box.maxWidth - _minLeader);
        final last = text.computeLineMetrics().last;
        text.dispose();
        return CustomPaint(
          foregroundPainter: _Leader(
            color: dots,
            from: last.width + 6,
            baseline: last.baseline,
          ),
          child: SizedBox(
            width: box.maxWidth,
            child: Padding(
              padding: const EdgeInsets.only(right: _minLeader),
              child: Text(title, style: style),
            ),
          ),
        );
      },
    );
  }
}

class _Leader extends CustomPainter {
  _Leader({required this.color, required this.from, required this.baseline});

  final Color color;
  final double from;
  final double baseline;

  @override
  void paint(Canvas canvas, Size size) {
    final dot = Paint()..color = color;
    for (var x = from; x < size.width - 1; x += 6) {
      canvas.drawCircle(Offset(x, baseline - 1), 0.9, dot);
    }
  }

  @override
  bool shouldRepaint(_Leader old) =>
      old.color != color || old.from != from || old.baseline != baseline;
}
