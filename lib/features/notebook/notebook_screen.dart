import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/library.dart';
import '../../theme/quire_palette.dart';
import '../../theme/quire_theme.dart';
import '../../widgets/book_objects.dart';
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
  late final Library _library = ref.read(libraryProvider.notifier);
  var _leaving = false;

  @override
  void dispose() {
    _library.lock(widget.notebookId);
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
              onPressed: () =>
                  Organize.notebookMenu(context, ref, book, inside: true),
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
                      _ContentsRow(
                        page: pages[i],
                        onTap: () => Organize.openPage(context, ref, pages[i]),
                        onHold: () => Organize.pageMenu(context, ref, pages[i]),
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
              child: RibbonButton(
                onPressed: () =>
                    Organize.newPage(context, ref, notebookId: book.id),
                label: 'New page in ${book.title}',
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
                Flexible(
                  child: Text(
                    page.displayTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: CustomPaint(
                      size: const Size(16, 6),
                      painter: _Leader(p.thread),
                    ),
                  ),
                ),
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

/// Dot leaders, as in a printed table of contents.
class _Leader extends CustomPainter {
  _Leader(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final dot = Paint()..color = color;
    for (var x = 2.0; x < size.width - 1; x += 6) {
      canvas.drawCircle(Offset(x, size.height - 2), 0.9, dot);
    }
  }

  @override
  bool shouldRepaint(_Leader old) => old.color != color;
}
