import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/library.dart';
import '../../theme/quire_palette.dart';
import '../../theme/quire_theme.dart';
import '../../widgets/book_objects.dart';
import '../../widgets/paper_ui.dart';
import '../organize/actions.dart';

/// W11: search titles, words and tags. Before typing, the tags; while
/// typing, notebooks then pages, with the match marked.
class IndexScreen extends ConsumerStatefulWidget {
  const IndexScreen({super.key});

  @override
  ConsumerState<IndexScreen> createState() => _IndexScreenState();
}

class _IndexScreenState extends ConsumerState<IndexScreen> {
  final _query = TextEditingController();
  String? _tag;

  @override
  void initState() {
    super.initState();
    _query.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  /// The title with each match marked, like a highlighter on paper.
  InlineSpan _marked(String text, QuirePalette p) {
    final q = _query.text.trim().toLowerCase();
    if (q.isEmpty) return TextSpan(text: text);
    final spans = <InlineSpan>[];
    final lower = text.toLowerCase();
    var at = 0;
    while (true) {
      final i = lower.indexOf(q, at);
      if (i < 0) break;
      spans
        ..add(TextSpan(text: text.substring(at, i)))
        ..add(
          TextSpan(
            text: text.substring(i, i + q.length),
            style: TextStyle(backgroundColor: p.brass.withValues(alpha: 0.3)),
          ),
        );
      at = i + q.length;
    }
    spans.add(TextSpan(text: text.substring(at)));
    return TextSpan(children: spans);
  }

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    final theme = Theme.of(context);
    final library = ref.watch(libraryProvider);
    final results = searchLibrary(library, _query.text, tag: _tag);
    final searching = _query.text.trim().isNotEmpty || _tag != null;
    final inset = MediaQuery.paddingOf(context).bottom;

    Widget none() => Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      child: Text(
        'None',
        style: theme.textTheme.labelSmall!.copyWith(color: p.inkSoft),
      ),
    );

    return PaperScaffold(
      titleWidget: TextField(
        controller: _query,
        autofocus: true,
        textInputAction: TextInputAction.search,
        style: QuireTheme.caslon(20).copyWith(color: p.ink),
        cursorColor: p.ink,
        decoration: InputDecoration(
          hintText: 'Search',
          border: InputBorder.none,
          hintStyle: QuireTheme.caslon(
            20,
            italic: true,
          ).copyWith(color: p.inkSoft),
        ),
      ),
      actions: [
        if (_query.text.isNotEmpty)
          IconButton(
            tooltip: 'Clear',
            icon: const Icon(Icons.close),
            onPressed: _query.clear,
          ),
      ],
      body: ListView(
        padding: EdgeInsets.only(bottom: 24 + inset),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          if (library.tags.isNotEmpty && (!searching || _tag != null)) ...[
            const SectionHeading('Tags', seed: 71),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Wrap(
                children: [
                  for (final t in library.tags)
                    Semantics(
                      button: true,
                      selected: _tag == t.name,
                      label: 'Tag ${t.name}',
                      excludeSemantics: true,
                      child: InkWell(
                        onTap: () => setState(
                          () => _tag = _tag == t.name ? null : t.name,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 36),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: _tag == t.name
                                        ? p.ink
                                        : Colors.transparent,
                                    width: 2,
                                  ),
                                ),
                              ),
                              child: TagTab(t),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (!searching && library.tags.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 40, 20, 0),
              child: Text(
                'Search titles, words and tags.',
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall!.copyWith(
                  color: p.inkSoft,
                  fontSize: 16,
                ),
              ),
            ),
          if (searching) ...[
            const SectionHeading('Notebooks', seed: 73),
            if (results.notebooks.isEmpty) none(),
            for (final nb in results.notebooks)
              ItemRow(
                title: nb.title,
                titleSpan: _marked(nb.title, p),
                sealed: nb.sealed,
                detail: nb.tags.map((t) => t.name).join(', ').ifEmpty(null),
                leading: Container(
                  width: 12,
                  height: 30,
                  decoration: BoxDecoration(
                    color: nb.cloth.of(p),
                    borderRadius: BorderRadius.circular(1.5),
                  ),
                ),
                onTap: () => Organize.openNotebook(context, ref, nb),
              ),
            const SectionHeading('Pages', seed: 79),
            if (results.pages.isEmpty) none(),
            for (final page in results.pages)
              ItemRow(
                title: page.displayTitle,
                titleSpan: _marked(page.displayTitle, p),
                sealed: page.sealed,
                detail:
                    '${library.notebook(page.notebookId)?.title ?? 'Shelf'}'
                    ' · ${dayLabel(page.edited)}',
                onTap: () => Organize.openPage(context, ref, page),
              ),
          ],
        ],
      ),
    );
  }
}

extension on String {
  String? ifEmpty(String? other) => isEmpty ? other : this;
}
