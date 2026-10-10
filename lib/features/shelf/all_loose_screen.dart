import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/library.dart';
import '../../widgets/cues.dart';
import '../../widgets/paper_route.dart';
import '../../widgets/paper_ui.dart';
import '../organize/actions.dart';

/// Every loose page when the desk holds more than eight: a simple list,
/// most recently edited first.
class AllLooseScreen extends ConsumerWidget {
  const AllLooseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loose = ref.watch(libraryProvider.select((s) => s.loose));
    final inset = MediaQuery.paddingOf(context).bottom;
    return PaperScaffold(
      title: 'Loose pages',
      body: ListView(
        padding: EdgeInsets.only(top: 8, bottom: 24 + inset),
        children: [
          for (final page in loose)
            Leaving(
              id: page.id,
              child: Builder(
                builder: (row) => ItemRow(
                  title: page.displayTitle,
                  sealed: page.sealed,
                  detail: [
                    dayLabel(page.edited),
                    if (page.tags.isNotEmpty)
                      page.tags.map((t) => t.name).join(', '),
                  ].join(' · '),
                  onTap: () => openPage(context, ref, page, from: rectOf(row)),
                  onLongPress: () => pageMenu(context, ref, page),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
