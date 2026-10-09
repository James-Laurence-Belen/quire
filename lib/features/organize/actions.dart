import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/settings.dart';
import '../../data/library.dart';
import '../../widgets/book_objects.dart';
import '../../widgets/paper_ui.dart';
import '../notebook/notebook_screen.dart';
import '../page/page_screen.dart';
import 'sheets.dart';

/// What people do with pages and notebooks, from any screen. Anything
/// that changes, moves or reveals a sealed item asks for its password
/// first, and reseals it afterwards (docs/design/15 §4 Seals).
class Organize {
  const Organize._();

  static Library _lib(WidgetRef ref) => ref.read(libraryProvider.notifier);

  /// Opens [id] with its password if it is sealed and closed. Null if
  /// they cancelled; true if it was opened here (and should reseal).
  static Future<bool?> _access(
    BuildContext context,
    WidgetRef ref,
    String id,
    String title,
  ) async {
    final s = ref.read(libraryProvider);
    final sealed = s.notebook(id)?.sealed ?? s.page(id)?.sealed ?? false;
    if (!sealed || s.isOpen(id)) return false;
    final ok = await showUnsealSheet(context, id: id, title: title);
    return ok ? true : null;
  }

  /// Runs [action] with every sealed item in [ids] open, then reseals
  /// what was opened for it (after [until], if given).
  static Future<void> _withAccess(
    BuildContext context,
    WidgetRef ref,
    Map<String, String> ids,
    Future<void> Function() action, {
    Future<void> Function()? until,
  }) async {
    final opened = <String>[];
    for (final e in ids.entries) {
      if (!context.mounted) return;
      final r = await _access(context, ref, e.key, e.value);
      if (r == null) {
        opened.forEach(_lib(ref).lock);
        return;
      }
      if (r) opened.add(e.key);
    }
    await action();
    if (until != null) await until();
    opened.forEach(_lib(ref).lock);
  }

  static bool _idle(BuildContext context) =>
      ModalRoute.of(context)?.isCurrent ?? true;

  // ------------------------------------------------------------- opening

  static Future<void> openPage(
    BuildContext context,
    WidgetRef ref,
    NotePage page,
  ) async {
    if (!_idle(context)) return;
    // Captured now: the tapped item may rebuild while the password
    // sheet is up.
    final navigator = Navigator.of(context);
    if (page.sealed && !ref.read(libraryProvider).isOpen(page.id)) {
      final ok = await showUnsealSheet(
        context,
        id: page.id,
        title: page.displayTitle,
      );
      if (!ok) return;
    }
    await navigator.push(
      MaterialPageRoute<void>(builder: (_) => PageScreen(pageId: page.id)),
    );
  }

  static Future<void> openNotebook(
    BuildContext context,
    WidgetRef ref,
    Notebook book,
  ) async {
    if (!_idle(context)) return;
    // Captured now: the tapped item may rebuild while the password
    // sheet is up.
    final navigator = Navigator.of(context);
    if (book.sealed && !ref.read(libraryProvider).isOpen(book.id)) {
      final ok = await showUnsealSheet(context, id: book.id, title: book.title);
      if (!ok) return;
    }
    await navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => NotebookScreen(notebookId: book.id),
      ),
    );
  }

  /// A new page, straight onto the editor (loose, or in a notebook).
  static void newPage(
    BuildContext context,
    WidgetRef ref, {
    String? notebookId,
  }) {
    if (!_idle(context)) return;
    final id = _lib(ref).createPage(notebookId: notebookId);
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => PageScreen(pageId: id)));
  }

  static Future<void> newNotebook(BuildContext context, WidgetRef ref) async {
    final made = await showNotebookSheet(context);
    if (made == null) return;
    _lib(ref).createNotebook(made.$1, made.$2);
    ref.read(hapticsProvider).thread();
  }

  // --------------------------------------------------------------- menus

  /// W10, for a page. [inside] when the page is already open on screen.
  static Future<void> pageMenu(
    BuildContext context,
    WidgetRef ref,
    NotePage page, {
    VoidCallback? onSelect,
    bool inside = false,
  }) async {
    final open = ref.read(libraryProvider).isOpen(page.id);
    final choice = await showPaperSheet<String>(
      context,
      padded: false,
      builder: (sheet) {
        void pick(String v) => Navigator.of(sheet).pop(v);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _MenuHeading(page.displayTitle, sealed: page.sealed),
            SheetAction(
              label: page.pinned ? 'Unpin' : 'Pin',
              leading: const Paperclip(height: 24, semanticLabel: null),
              onTap: () => pick('pin'),
            ),
            SheetAction(
              label: 'Tags',
              icon: Icons.label_outline,
              onTap: () => pick('tags'),
            ),
            SheetAction(
              label: 'Move to…',
              icon: Icons.arrow_forward,
              onTap: () => pick('move'),
            ),
            if (page.notebookId == null && !page.sealed)
              SheetAction(
                label: 'Seal',
                leading: const WaxSeal(size: 22, semanticLabel: null),
                onTap: () => pick('seal'),
              ),
            if (page.sealed && inside && open) ...[
              SheetAction(
                label: 'Change password',
                icon: Icons.key_outlined,
                onTap: () => pick('password'),
              ),
              SheetAction(
                label: 'Remove seal',
                icon: Icons.lock_open_outlined,
                onTap: () => pick('unseal'),
              ),
            ],
            if (onSelect != null)
              SheetAction(
                label: 'Select',
                icon: Icons.check_circle_outline,
                onTap: () => pick('select'),
              ),
            const _MenuThread(),
            SheetAction(
              label: 'Delete',
              icon: Icons.shopping_basket_outlined,
              onTap: () => pick('delete'),
            ),
          ],
        );
      },
    );
    if (choice == null || !context.mounted) return;
    final ids = {page.id: page.displayTitle};
    switch (choice) {
      case 'pin':
        await _withAccess(
          context,
          ref,
          ids,
          () async => _lib(ref).setPinned(page.id, !page.pinned),
        );
      case 'tags':
        await _withAccess(context, ref, ids, () async {
          final tags = await showTagsSheet(context, current: page.tags);
          if (tags != null) _lib(ref).setTags(page.id, tags);
        });
      case 'move':
        await movePages(context, ref, [page]);
      case 'seal':
        await showSealSheet(
          context,
          title: page.displayTitle,
          onSeal: (pw) => _lib(ref).seal(page.id, pw),
        );
      case 'password':
        await showSealSheet(
          context,
          title: page.displayTitle,
          change: true,
          onSeal: (pw) => _lib(ref).changePassword(page.id, pw),
        );
      case 'unseal':
        if (await confirm(
          context,
          title: 'Remove the seal?',
          message: 'Anyone with this phone open will be able to read it.',
          action: 'Remove seal',
        )) {
          await _lib(ref).removeSeal(page.id);
        }
      case 'select':
        onSelect?.call();
      case 'delete':
        await deletePages(context, ref, [page]);
    }
  }

  /// W10, for a notebook. [inside] when it is open on screen.
  static Future<void> notebookMenu(
    BuildContext context,
    WidgetRef ref,
    Notebook book, {
    bool inside = false,
  }) async {
    final open = ref.read(libraryProvider).isOpen(book.id);
    final choice = await showPaperSheet<String>(
      context,
      padded: false,
      builder: (sheet) {
        void pick(String v) => Navigator.of(sheet).pop(v);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _MenuHeading(book.title, sealed: book.sealed),
            SheetAction(
              label: book.pinned ? 'Unpin' : 'Pin',
              leading: const Paperclip(height: 24, semanticLabel: null),
              onTap: () => pick('pin'),
            ),
            SheetAction(
              label: 'Edit notebook',
              icon: Icons.edit_outlined,
              onTap: () => pick('edit'),
            ),
            SheetAction(
              label: 'Tags',
              icon: Icons.label_outline,
              onTap: () => pick('tags'),
            ),
            if (!book.sealed)
              SheetAction(
                label: 'Seal',
                leading: const WaxSeal(size: 22, semanticLabel: null),
                onTap: () => pick('seal'),
              ),
            if (book.sealed && inside && open) ...[
              SheetAction(
                label: 'Change password',
                icon: Icons.key_outlined,
                onTap: () => pick('password'),
              ),
              SheetAction(
                label: 'Remove seal',
                icon: Icons.lock_open_outlined,
                onTap: () => pick('unseal'),
              ),
            ],
            const _MenuThread(),
            SheetAction(
              label: 'Delete',
              icon: Icons.shopping_basket_outlined,
              onTap: () => pick('delete'),
            ),
          ],
        );
      },
    );
    if (choice == null || !context.mounted) return;
    final ids = {book.id: book.title};
    switch (choice) {
      case 'pin':
        await _withAccess(
          context,
          ref,
          ids,
          () async => _lib(ref).setPinned(book.id, !book.pinned),
        );
      case 'edit':
        await _withAccess(context, ref, ids, () async {
          final made = await showNotebookSheet(context, editing: book);
          if (made != null) {
            _lib(ref).editNotebook(book.id, title: made.$1, cloth: made.$2);
          }
        });
      case 'tags':
        await _withAccess(context, ref, ids, () async {
          final tags = await showTagsSheet(context, current: book.tags);
          if (tags != null) _lib(ref).setTags(book.id, tags);
        });
      case 'seal':
        await showSealSheet(
          context,
          title: book.title,
          // Sealing closes it; the open notebook returns to the Shelf.
          onSeal: (pw) => _lib(ref).seal(book.id, pw),
        );
      case 'password':
        await showSealSheet(
          context,
          title: book.title,
          change: true,
          onSeal: (pw) => _lib(ref).changePassword(book.id, pw),
        );
      case 'unseal':
        if (await confirm(
          context,
          title: 'Remove the seal?',
          message:
              'Its pages will open without a password, and the Index will '
              'find them.',
          action: 'Remove seal',
        )) {
          await _lib(ref).removeSeal(book.id);
        }
      case 'delete':
        await deleteNotebook(context, ref, book);
    }
  }

  // ------------------------------------------------------------- moving

  /// Move to…: a list of notebooks, plus Shelf.
  static Future<void> movePages(
    BuildContext context,
    WidgetRef ref,
    List<NotePage> pages,
  ) async {
    final from = pages.map((p) => p.notebookId).toSet();
    final target = await showMoveToSheet(
      context,
      ref,
      from: from.length == 1 ? from.first : '',
    );
    if (target == null || !context.mounted) return;
    await _moveInto(
      context,
      ref,
      pages,
      target == shelf ? null : ref.read(libraryProvider).notebook(target),
    );
  }

  /// Dropping a loose page onto a spine.
  static Future<void> dropOnSpine(
    BuildContext context,
    WidgetRef ref,
    NotePage page,
    Notebook book,
  ) => _moveInto(context, ref, [page], book);

  static Future<void> _moveInto(
    BuildContext context,
    WidgetRef ref,
    List<NotePage> pages,
    Notebook? into,
  ) async {
    final ids = <String, String>{
      for (final p in pages)
        if (p.sealed) p.id: p.displayTitle,
      if (into != null && into.sealed) into.id: into.title,
    };
    await _withAccess(context, ref, ids, () async {
      _lib(ref).moveTo([for (final p in pages) p.id], into?.id);
      ref.read(hapticsProvider).light();
    });
  }

  /// Dropping one loose page onto another, or Select → Make notebook.
  static Future<void> makeNotebook(
    BuildContext context,
    WidgetRef ref,
    List<NotePage> pages,
  ) async {
    final ids = {
      for (final p in pages)
        if (p.sealed) p.id: p.displayTitle,
    };
    await _withAccess(context, ref, ids, () async {
      final made = await showNotebookSheet(context);
      if (made == null) return;
      _lib(ref).makeNotebook(made.$1, made.$2, [for (final p in pages) p.id]);
      ref.read(hapticsProvider).thread();
    });
  }

  // ------------------------------------------------------------ deleting

  static Future<void> deletePages(
    BuildContext context,
    WidgetRef ref,
    List<NotePage> pages,
  ) async {
    final ids = {
      for (final p in pages)
        if (p.sealed) p.id: p.displayTitle,
    };
    final messenger = ScaffoldMessenger.of(context);
    await _withAccess(
      context,
      ref,
      ids,
      () async {
        for (final p in pages) {
          _lib(ref).deletePage(p.id);
        }
      },
      // Undo needs no password, so sealed pages stay open until the slip
      // goes.
      until: () => _undoSlip(messenger, () => _lib(ref).putBack(pages: pages)),
    );
  }

  static Future<void> deleteNotebook(
    BuildContext context,
    WidgetRef ref,
    Notebook book,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    await _withAccess(
      context,
      ref,
      {if (book.sealed) book.id: book.title},
      () async {
        final now = ref.read(libraryProvider).notebook(book.id) ?? book;
        final how = await showDeleteNotebookSheet(context, now);
        if (how == null) return;
        final pages = [
          for (final p in ref.read(libraryProvider).pages)
            if (p.notebookId == book.id) p,
        ];
        _lib(
          ref,
        ).deleteNotebook(book.id, withPages: how == NotebookDeletion.withPages);
        await _undoSlip(
          messenger,
          () => _lib(ref).putBack(notebook: now, pages: pages),
        );
      },
    );
  }

  static Future<void> _undoSlip(
    ScaffoldMessengerState messenger,
    VoidCallback onUndo,
  ) async {
    messenger.hideCurrentSnackBar();
    final slip = messenger.showSnackBar(
      SnackBar(
        content: const Text('Moved to the basket'),
        duration: const Duration(seconds: 5),
        persist: false,
        action: SnackBarAction(label: 'Undo', onPressed: onUndo),
      ),
    );
    await slip.closed;
  }
}

class _MenuHeading extends StatelessWidget {
  const _MenuHeading(this.title, {required this.sealed});

  final String title;
  final bool sealed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 6, 24, 8),
    child: Row(
      children: [
        Expanded(child: SheetTitle(title)),
        if (sealed) ...[const SizedBox(width: 10), const WaxSeal(size: 26)],
      ],
    ),
  );
}

class _MenuThread extends StatelessWidget {
  const _MenuThread();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 6),
    child: StitchedThread(seed: 53),
  );
}
