import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/library.dart';
import '../../theme/quire_palette.dart';
import '../../widgets/book_objects.dart';
import '../../widgets/paper_ui.dart';
import '../organize/sheets.dart';

/// W12: what was deleted, kept for 30 days. Restore puts it back where it
/// was; Delete forever and Empty basket are confirmed first.
class BasketScreen extends ConsumerWidget {
  const BasketScreen({super.key});

  Future<void> _restore(
    BuildContext context,
    WidgetRef ref,
    BasketEntry e,
  ) async {
    final lib = ref.read(libraryProvider.notifier);
    final key = e.keyId;
    if (key != null && !ref.read(libraryProvider).isOpen(key)) {
      if (!lib.hasSeal(key)) {
        say(context, "Its notebook is gone, so it can't be opened again.");
        return;
      }
      final title = e.isNotebook || key == e.id
          ? e.title
          : 'The notebook it was in';
      final ok = await showUnsealSheet(context, id: key, title: title);
      if (!ok) return;
      lib.restore(e.id);
      lib.lock(key);
    } else {
      lib.restore(e.id);
    }
    if (context.mounted) say(context, 'Restored');
  }

  Future<void> _forever(
    BuildContext context,
    WidgetRef ref,
    BasketEntry e,
  ) async {
    if (await confirm(
      context,
      title: 'Delete forever?',
      message: '"${e.title}" will be gone for good. This can\'t be undone.',
      action: 'Delete forever',
    )) {
      ref.read(libraryProvider.notifier).deleteForever(e.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = QuirePalette.of(context);
    final basket = ref.watch(libraryProvider.select((s) => s.basket));
    final now = DateTime.now();
    final inset = MediaQuery.paddingOf(context).bottom;
    return PaperScaffold(
      title: 'Basket',
      body: basket.isEmpty
          ? Center(
              child: Text(
                'Nothing in the basket.',
                style: Theme.of(context).textTheme.labelSmall!.copyWith(
                  color: p.inkSoft,
                  fontSize: 16,
                ),
              ),
            )
          : ListView(
              padding: EdgeInsets.only(top: 8, bottom: 24 + inset),
              children: [
                for (final e in basket)
                  ItemRow(
                    title: e.title,
                    sealed: e.sealed,
                    detail: [
                      if (e.isNotebook)
                        'Notebook${e.pages > 0 ? ', ${e.pages} ${e.pages == 1 ? 'page' : 'pages'}' : ''}',
                      '${e.daysLeft(now)} days left',
                    ].join(' · '),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextButton(
                          onPressed: () => _restore(context, ref, e),
                          style: TextButton.styleFrom(
                            foregroundColor: p.ink,
                            minimumSize: const Size(48, 48),
                          ),
                          child: const Text('Restore'),
                        ),
                        PopupMenuButton<String>(
                          tooltip: 'More for ${e.title}',
                          icon: const Icon(Icons.more_vert),
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: 'forever',
                              child: Text('Delete forever'),
                            ),
                          ],
                          onSelected: (_) => _forever(context, ref, e),
                        ),
                      ],
                    ),
                  ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 12, 20, 4),
                  child: SizedBox(height: 6, child: StitchedThread(seed: 13)),
                ),
                Center(
                  child: TextButton(
                    onPressed: () async {
                      if (await confirm(
                        context,
                        title: 'Empty the basket?',
                        message:
                            'Everything in it will be gone for good. This '
                            "can't be undone.",
                        action: 'Empty basket',
                      )) {
                        ref.read(libraryProvider.notifier).emptyBasket();
                      }
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: p.ink,
                      minimumSize: const Size(48, 48),
                      textStyle: Theme.of(context).textTheme.titleMedium,
                    ),
                    child: const Text('Empty basket'),
                  ),
                ),
              ],
            ),
    );
  }
}
