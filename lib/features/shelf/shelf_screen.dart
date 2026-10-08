import 'package:flutter/material.dart';

import '../../theme/quire_palette.dart';
import '../../theme/quire_theme.dart';
import '../../widgets/book_objects.dart';
import '../../widgets/index_card.dart';
import '../../widgets/ringed_notebook.dart';
import 'sample_shelf.dart';

/// Home: notebooks bound on rings, loose pages as index cards.
class ShelfScreen extends StatelessWidget {
  const ShelfScreen({
    super.key,
    required this.lamplight,
    required this.onToggleLamp,
  });

  final bool lamplight;
  final VoidCallback onToggleLamp;

  static double _tabHeadroom(BuildContext context) {
    final overhang = TagTabs.heightOf(context) - RingedNotebook.ringClearance;
    return overhang > 0 ? overhang : 0;
  }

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

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(child: WaxSeal(size: 30)),
            SizedBox(width: 10),
            Text('Quire'),
          ],
        ),
        titleSpacing: 16,
        actions: [
          IconButton(
            tooltip: lamplight ? 'Switch to Daylight' : 'Switch to Lamplight',
            onPressed: onToggleLamp,
            icon: Icon(lamplight ? Icons.lightbulb : Icons.lightbulb_outline),
            color: lamplight ? const Color(0xFFF2C66B) : p.onBox,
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
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _notYet(context),
        icon: const Icon(Icons.add),
        label: const Text('New page'),
      ),
      body: CustomScrollView(
        slivers: [
          _Heading('Pinned', count: samplePinned.length),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList.list(
              children: [
                for (final page in samplePinned)
                  IndexCard(
                    title: page.title,
                    stamp: page.stamp,
                    pinned: true,
                    onTap: () => _notYet(context),
                  ),
              ],
            ),
          ),
          _Heading('Notebooks', count: sampleNotebooks.length),
          SliverToBoxAdapter(
            child: SizedBox(
              height:
                  RingedNotebook.ringClearance +
                  RingedNotebook.coverHeight +
                  RingedNotebook.stackDepth(
                    sampleNotebooks.fold(
                      0,
                      (m, nb) => nb.pages > m ? nb.pages : m,
                    ),
                  ) +
                  _tabHeadroom(context) +
                  6,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                // Headroom so cover tabs (taller with large text) aren't clipped.
                padding: EdgeInsets.fromLTRB(20, _tabHeadroom(context), 20, 0),
                itemCount: sampleNotebooks.length,
                separatorBuilder: (_, _) => const SizedBox(width: 16),
                itemBuilder: (context, i) {
                  final nb = sampleNotebooks[i];
                  return Align(
                    alignment: Alignment.topCenter,
                    child: RingedNotebook(
                      title: nb.title,
                      stock: nb.stock,
                      pages: nb.pages,
                      tags: nb.tags,
                      sealed: nb.sealed,
                      pinned: nb.pinned,
                      onTap: () => _notYet(context),
                    ),
                  );
                },
              ),
            ),
          ),
          _Heading('Loose pages', count: sampleLoosePages.length),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 112 + bottomInset),
            sliver: SliverList.separated(
              itemCount: sampleLoosePages.length,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (context, i) {
                final page = sampleLoosePages[i];
                return IndexCard(
                  title: page.title,
                  stamp: page.stamp,
                  tags: page.tags,
                  sealed: page.sealed,
                  onTap: () => _notYet(context),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text, {required this.count});

  final String text;
  final int count;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 10),
      sliver: SliverToBoxAdapter(
        child: Semantics(
          header: true,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(text, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(width: 10),
              Text('$count', style: QuireTheme.typed(p.onGroundSoft, size: 14)),
            ],
          ),
        ),
      ),
    );
  }
}
