import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/settings.dart';
import '../../data/library.dart';
import '../../theme/quire_palette.dart';
import '../../theme/quire_theme.dart';
import '../../widgets/book_objects.dart';
import '../../widgets/paper_ui.dart';

/// Cancel on the left, the sheet's own word on the right.
class _Buttons extends StatelessWidget {
  const _Buttons({required this.action, required this.onAction});

  final String action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: QuietButton(
          label: 'Cancel',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: InkButton(label: action, onPressed: onAction),
      ),
    ],
  );
}

// ------------------------------------------------------------------ seal

/// W8: seal an item with a new password (or change it while open).
/// Seals inside the sheet, so it stays up while the key is made.
Future<bool> showSealSheet(
  BuildContext context, {
  required String title,
  required Future<void> Function(String password) onSeal,
  bool change = false,
}) async {
  final done = await showPaperSheet<bool>(
    context,
    builder: (_) => _SealSheet(title: title, onSeal: onSeal, change: change),
  );
  return done ?? false;
}

class _SealSheet extends ConsumerStatefulWidget {
  const _SealSheet({
    required this.title,
    required this.onSeal,
    required this.change,
  });

  final String title;
  final Future<void> Function(String password) onSeal;
  final bool change;

  @override
  ConsumerState<_SealSheet> createState() => _SealSheetState();
}

class _SealSheetState extends ConsumerState<_SealSheet>
    with SingleTickerProviderStateMixin {
  final _first = TextEditingController();
  final _second = TextEditingController();
  late final _press = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );
  String? _error;
  var _busy = false;
  var _shakes = 0;

  @override
  void dispose() {
    _first.dispose();
    _second.dispose();
    _press.dispose();
    super.dispose();
  }

  Future<void> _seal() async {
    if (_first.text.isEmpty) return;
    if (_first.text != _second.text) {
      ref.read(hapticsProvider).wrong();
      setState(() {
        _error = "Passwords don't match.";
        _shakes++;
      });
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    await widget.onSeal(_first.text);
    if (!mounted) return;
    // The seal drops in and presses onto the item.
    ref.read(hapticsProvider).press();
    if (!MediaQuery.disableAnimationsOf(context)) {
      await _press.forward();
    }
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: AnimatedBuilder(
            animation: _press,
            builder: (context, child) {
              final t = Curves.easeOutCubic.transform(_press.value);
              final pressed = still
                  ? 1.0
                  : 1.0 + 0.12 * (1 - (2 * t - 1).abs());
              return Transform.scale(scale: pressed, child: child);
            },
            child: const WaxSeal(size: 56, semanticLabel: null),
          ),
        ),
        const SizedBox(height: 14),
        SheetTitle(
          widget.change ? 'Change password' : 'Seal "${widget.title}"',
          center: true,
        ),
        const SizedBox(height: 10),
        const SheetNote(
          'If you forget this password, no one can open this, not even you. '
          'The title stays visible.',
          strong: true,
          center: true,
        ),
        const SizedBox(height: 12),
        Shake(
          trigger: _shakes,
          child: Column(
            children: [
              InkField(
                controller: _first,
                label: widget.change ? 'New password' : 'Password',
                obscure: true,
                autofocus: true,
                last: false,
              ),
              const SizedBox(height: 6),
              InkField(
                controller: _second,
                label: 'Confirm',
                obscure: true,
                onSubmitted: (_) => _seal(),
              ),
            ],
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          SheetNote(_error!, strong: true),
        ],
        const SizedBox(height: 22),
        _Buttons(
          action: _busy ? 'Sealing…' : (widget.change ? 'Done' : 'Seal'),
          onAction: _busy ? null : _seal,
        ),
      ],
    );
  }
}

/// W9: the password for a sealed item. True once it is open.
Future<bool> showUnsealSheet(
  BuildContext context, {
  required String id,
  required String title,
}) async {
  final done = await showPaperSheet<bool>(
    context,
    builder: (_) => _UnsealSheet(id: id, title: title),
  );
  return done ?? false;
}

class _UnsealSheet extends ConsumerStatefulWidget {
  const _UnsealSheet({required this.id, required this.title});

  final String id;
  final String title;

  @override
  ConsumerState<_UnsealSheet> createState() => _UnsealSheetState();
}

class _UnsealSheetState extends ConsumerState<_UnsealSheet>
    with SingleTickerProviderStateMixin {
  final _password = TextEditingController();
  late final _lift = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );
  var _wrong = false;
  var _busy = false;
  var _shakes = 0;

  @override
  void dispose() {
    _password.dispose();
    _lift.dispose();
    super.dispose();
  }

  Future<void> _unseal() async {
    if (_password.text.isEmpty) return;
    setState(() => _busy = true);
    final ok = await ref
        .read(libraryProvider.notifier)
        .unlock(widget.id, _password.text);
    if (!mounted) return;
    final haptics = ref.read(hapticsProvider);
    if (!ok) {
      haptics.wrong();
      setState(() {
        _busy = false;
        _wrong = true;
        _shakes++;
      });
      return;
    }
    haptics.light();
    // The seal lifts and fades, then the item opens.
    if (!MediaQuery.disableAnimationsOf(context)) await _lift.forward();
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: AnimatedBuilder(
            animation: _lift,
            builder: (context, child) => Opacity(
              opacity: 1 - _lift.value,
              child: Transform.translate(
                offset: Offset(0, -16 * Curves.easeOut.transform(_lift.value)),
                child: child,
              ),
            ),
            child: const WaxSeal(size: 56, semanticLabel: null),
          ),
        ),
        const SizedBox(height: 14),
        SheetTitle(widget.title, center: true),
        const SizedBox(height: 12),
        Shake(
          trigger: _shakes,
          child: InkField(
            controller: _password,
            label: 'Password',
            obscure: true,
            autofocus: true,
            onSubmitted: (_) => _unseal(),
          ),
        ),
        if (_wrong) ...[
          const SizedBox(height: 12),
          const SheetNote("That isn't it.", strong: true),
        ],
        const SizedBox(height: 22),
        _Buttons(
          action: _busy ? 'Opening…' : 'Unseal',
          onAction: _busy ? null : _unseal,
        ),
      ],
    );
  }
}

// -------------------------------------------------------------- notebook

/// W14: name and cloth for a new notebook, or editing one.
Future<(String, Cloth)?> showNotebookSheet(
  BuildContext context, {
  Notebook? editing,
}) => showPaperSheet<(String, Cloth)>(
  context,
  builder: (_) => _NotebookSheet(editing: editing),
);

class _NotebookSheet extends StatefulWidget {
  const _NotebookSheet({this.editing});

  final Notebook? editing;

  @override
  State<_NotebookSheet> createState() => _NotebookSheetState();
}

class _NotebookSheetState extends State<_NotebookSheet> {
  late final _name = TextEditingController(text: widget.editing?.title);
  late var _cloth = widget.editing?.cloth ?? Cloth.bottleGreen;

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _done() {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    Navigator.of(context).pop((name, _cloth));
  }

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetTitle(widget.editing == null ? 'New notebook' : 'Edit notebook'),
        const SizedBox(height: 8),
        InkField(
          controller: _name,
          label: 'Name',
          autofocus: widget.editing == null,
          maxLength: Notebook.maxTitle,
          onSubmitted: (_) => _done(),
        ),
        const SizedBox(height: 20),
        Text(
          'Cloth',
          style: QuireTheme.caslon(16, italic: true).copyWith(color: p.inkSoft),
        ),
        const SizedBox(height: 10),
        _SwatchRows(
          perRow: 4,
          children: [
            for (final cloth in Cloth.values)
              _Swatch(
                color: cloth.of(p),
                label: cloth.label,
                selected: cloth == _cloth,
                onTap: () => setState(() => _cloth = cloth),
              ),
          ],
        ),
        const SizedBox(height: 24),
        _Buttons(
          action: widget.editing == null ? 'Create' : 'Done',
          onAction: _name.text.trim().isEmpty ? null : _done,
        ),
      ],
    );
  }
}

/// A colour choice drawn as the thing it colours: a little cloth spine
/// with two gilt bands, or an index tab. The chosen one wears an ink ring.
class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
    this.tab = false,
  });

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// An index tab (tags) rather than a spine (cloth).
  final bool tab;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    final shape = tab
        ? const BorderRadius.vertical(top: Radius.circular(7))
        : BorderRadius.circular(2);
    return Semantics(
      label: label,
      selected: selected,
      button: true,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 30,
        child: SizedBox(
          height: tab ? 48 : 72,
          child: Center(
            child: Container(
              width: tab ? 40 : 30,
              height: tab ? 26 : 58,
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                borderRadius: tab
                    ? const BorderRadius.vertical(top: Radius.circular(9))
                    : BorderRadius.circular(4),
                border: Border.all(
                  color: selected ? p.ink : Colors.transparent,
                  width: 2,
                ),
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: shape,
                  boxShadow: [
                    BoxShadow(
                      color: p.shadow,
                      offset: const Offset(0, 1),
                      blurRadius: 2,
                    ),
                  ],
                ),
                child: tab
                    ? null
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          for (var i = 0; i < 2; i++)
                            Container(
                              height: 1.2,
                              margin: const EdgeInsets.symmetric(
                                horizontal: 3,
                                vertical: 6,
                              ),
                              color: Cloth.foilOf(p).withValues(alpha: 0.7),
                            ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Swatches in even columns, filling the sheet's width.
class _SwatchRows extends StatelessWidget {
  const _SwatchRows({required this.perRow, required this.children});

  final int perRow;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var r = 0; r < children.length; r += perRow)
        Row(
          children: [
            for (var i = r; i < r + perRow; i++)
              Expanded(
                child: i < children.length ? children[i] : const SizedBox(),
              ),
          ],
        ),
    ],
  );
}

/// W15: what happens to a notebook's pages.
enum NotebookDeletion { returnPages, withPages }

Future<NotebookDeletion?> showDeleteNotebookSheet(
  BuildContext context,
  Notebook notebook,
) => showPaperSheet<NotebookDeletion>(
  context,
  builder: (sheet) {
    final n = notebook.pages;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetTitle('Delete "${notebook.title}"?'),
        const SizedBox(height: 8),
        SheetNote(
          n == 0 ? "It's empty." : 'It has $n ${n == 1 ? 'page' : 'pages'}.',
        ),
        const SizedBox(height: 22),
        if (n > 0) ...[
          InkOutlineButton(
            label: 'Return pages to Shelf',
            onPressed: () =>
                Navigator.of(sheet).pop(NotebookDeletion.returnPages),
          ),
          const SizedBox(height: 10),
          InkOutlineButton(
            label: 'Delete pages too',
            onPressed: () =>
                Navigator.of(sheet).pop(NotebookDeletion.withPages),
          ),
        ] else
          InkButton(
            label: 'Delete',
            onPressed: () =>
                Navigator.of(sheet).pop(NotebookDeletion.withPages),
          ),
        const SizedBox(height: 6),
        QuietButton(
          label: 'Cancel',
          onPressed: () => Navigator.of(sheet).pop(),
        ),
      ],
    );
  },
);

// ------------------------------------------------------------------ tags

const tabColorNames = {
  TabColor.ochre: 'Ochre',
  TabColor.sage: 'Sage',
  TabColor.rose: 'Rose',
  TabColor.slateBlue: 'Slate blue',
  TabColor.lavender: 'Lavender',
  TabColor.clay: 'Clay',
};

/// W16: tap tags to put them on or take them off; add a new one.
Future<List<TagTabData>?> showTagsSheet(
  BuildContext context, {
  required List<TagTabData> current,
}) => showPaperSheet<List<TagTabData>>(
  context,
  builder: (_) => _TagsSheet(current: current),
);

class _TagsSheet extends ConsumerStatefulWidget {
  const _TagsSheet({required this.current});

  final List<TagTabData> current;

  @override
  ConsumerState<_TagsSheet> createState() => _TagsSheetState();
}

class _TagsSheetState extends ConsumerState<_TagsSheet> {
  static const maxName = 24;

  late final _chosen = [...widget.current];
  late final _known = <TagTabData>[
    ...ref.read(libraryProvider).tags,
    for (final t in widget.current)
      if (!ref.read(libraryProvider).tags.any((k) => k.name == t.name)) t,
  ];
  final _name = TextEditingController();
  var _color = TabColor.ochre;

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool _isOn(TagTabData t) => _chosen.any((c) => c.name == t.name);

  void _toggle(TagTabData t) => setState(() {
    if (_isOn(t)) {
      _chosen.removeWhere((c) => c.name == t.name);
    } else {
      _chosen.add(t);
    }
  });

  void _add() {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    final existing = _known.where((k) => k.name == name).firstOrNull;
    final tag =
        existing ?? ref.read(libraryProvider.notifier).newTag(name, _color);
    setState(() {
      if (existing == null) _known.add(tag);
      if (!_isOn(tag)) _chosen.add(tag);
      _name.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SheetTitle('Tags'),
        const SizedBox(height: 14),
        if (_known.isEmpty)
          const SheetNote('No tags yet. Add the first one below.')
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in _known)
                Semantics(
                  label: t.name,
                  selected: _isOn(t),
                  button: true,
                  excludeSemantics: true,
                  child: InkWell(
                    onTap: () => _toggle(t),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 22,
                            child: _isOn(t)
                                ? Icon(Icons.check, size: 20, color: p.ink)
                                : null,
                          ),
                          TagTab(t),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        const SizedBox(height: 18),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: InkField(
                controller: _name,
                label: 'New tag',
                maxLength: maxName,
                onSubmitted: (_) => _add(),
              ),
            ),
            QuietButton(
              label: 'Add',
              onPressed: _name.text.trim().isEmpty ? null : _add,
            ),
          ],
        ),
        const SizedBox(height: 6),
        _SwatchRows(
          perRow: 6,
          children: [
            for (final c in TabColor.values)
              _Swatch(
                color: c.fill(p),
                label: tabColorNames[c]!,
                selected: c == _color,
                tab: true,
                onTap: () => setState(() => _color = c),
              ),
          ],
        ),
        const SizedBox(height: 18),
        Align(
          alignment: Alignment.centerRight,
          child: InkButton(
            label: 'Done',
            onPressed: () {
              if (_name.text.trim().isNotEmpty) _add();
              Navigator.of(context).pop(_chosen);
            },
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- move to

/// Where to: a notebook's id, or [shelf].
const shelf = '';

Future<String?> showMoveToSheet(
  BuildContext context,
  WidgetRef ref, {
  String? from,
}) {
  final books = ref.read(libraryProvider).notebooks;
  return showPaperSheet<String>(
    context,
    padded: false,
    builder: (sheet) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(24, 8, 24, 8),
          child: SheetTitle('Move to…'),
        ),
        if (from != null)
          SheetAction(
            label: 'Shelf',
            icon: Icons.article_outlined,
            onTap: () => Navigator.of(sheet).pop(shelf),
          ),
        for (final b in books)
          if (b.id != from)
            SheetAction(
              label: b.title,
              leading: _ClothMark(b),
              onTap: () => Navigator.of(sheet).pop(b.id),
            ),
        if (books.isEmpty || (books.length == 1 && books.first.id == from))
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 4, 24, 12),
            child: SheetNote('No other notebooks yet.'),
          ),
      ],
    ),
  );
}

/// A tiny spine in the notebook's cloth, sealed if it is.
class _ClothMark extends StatelessWidget {
  const _ClothMark(this.book);

  final Notebook book;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        Container(
          width: 14,
          height: 26,
          decoration: BoxDecoration(
            color: book.cloth.of(p),
            borderRadius: BorderRadius.circular(1.5),
          ),
        ),
        if (book.sealed) const WaxSeal(size: 14, semanticLabel: 'sealed'),
      ],
    );
  }
}

// ---------------------------------------------------------------- confirm

/// Confirms a permanent action.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
}) async {
  final ok = await showPaperSheet<bool>(
    context,
    builder: (sheet) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetTitle(title),
        const SizedBox(height: 8),
        SheetNote(message),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: QuietButton(
                label: 'Cancel',
                onPressed: () => Navigator.of(sheet).pop(false),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: InkButton(
                label: action,
                onPressed: () => Navigator.of(sheet).pop(true),
              ),
            ),
          ],
        ),
      ],
    ),
  );
  return ok ?? false;
}
