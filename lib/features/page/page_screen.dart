import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/settings.dart';
import '../../data/library.dart';
import '../../theme/quire_palette.dart';
import '../../theme/quire_theme.dart';
import '../../widgets/book_objects.dart';
import '../../widgets/room.dart';
import '../organize/actions.dart';
import 'ink_strip.dart';

/// One page: a single ruled sheet. Title first, then the body on the 30px
/// ruling, closed by the end mark (docs/design/09 W7).
class PageScreen extends ConsumerStatefulWidget {
  const PageScreen({super.key, required this.pageId});

  final String pageId;

  @override
  ConsumerState<PageScreen> createState() => _PageScreenState();
}

class _PageScreenState extends ConsumerState<PageScreen>
    with WidgetsBindingObserver {
  /// The writing rhythm: 30px at normal text size, growing with the
  /// phone's text size so words always sit on the ruling.
  double _rhythm = 30;
  static const _margin = 56.0;

  /// The widest a sheet grows, so a line of writing stays about 60
  /// characters on large phones and unfolded foldables.
  static const _sheetMax = 600.0;

  late final Library _library;
  late final QuillController _quill;
  late final TextEditingController _title;
  final _editorFocus = FocusNode();
  final _scroll = ScrollController();
  StreamSubscription<DocChange>? _changes;
  Timer? _debounce;
  var _syncingStrikes = false;

  /// The checklist line just ticked, while its ink is drawn: its strike
  /// waits for the drawn one to reach the end of the words.
  Node? _inking;
  Timer? _inked;

  @override
  void initState() {
    super.initState();
    _library = ref.read(libraryProvider.notifier);
    final page = ref.read(libraryProvider).page(widget.pageId)!;
    _title = TextEditingController(text: page.title);
    _quill = QuillController(
      document: Document.fromJson(page.body),
      selection: const TextSelection.collapsed(offset: 0),
    );
    // Normalize before listening for edits: only Quire's formatting is
    // kept, and checked items are struck.
    _normalize();
    _changes = _quill.document.changes.listen((_) {
      if (_syncingStrikes) return;
      _normalize();
      _scheduleSave();
    });
    WidgetsBinding.instance.addObserver(this);
    _title.addListener(_scheduleSave);
    _editorFocus.addListener(() => setState(() {}));
    if (page.isBlank) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _titleFocus.requestFocus(),
      );
    }
  }

  final _titleFocus = FocusNode();

  /// Leaving the app (home, switch, screen off) saves right away rather
  /// than waiting for the pause in typing.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _save();
  }

  /// Gone (deleted, moved into a sealed notebook) or resealed (screen
  /// off): back to where it was opened from.
  var _closing = false;
  void _close() {
    if (_closing) return;
    _closing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).maybePop();
    });
  }

  @override
  void dispose() {
    // A sealed page reseals when it is left.
    // After this frame: changing the library while the tree is being
    // torn down would be dropped.
    final library = _library;
    final id = widget.pageId;
    Future.microtask(() => library.lock(id));
    WidgetsBinding.instance.removeObserver(this);
    _debounce?.cancel();
    _inked?.cancel();
    _changes?.cancel();
    _quill.dispose();
    _title.dispose();
    _editorFocus.dispose();
    _titleFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scheduleSave() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), _save);
  }

  void _save() {
    _debounce?.cancel();
    _library.savePage(
      widget.pageId,
      title: _title.text.replaceAll(RegExp(r'\s*[\r\n]+\s*'), ' ').trim(),
      body: _quill.document.toDelta().toJson().cast<Map<String, dynamic>>(),
    );
  }

  void _normalize() {
    _syncingStrikes = true;
    try {
      _sanitize();
    } finally {
      _syncingStrikes = false;
    }
    _syncStrikes();
  }

  static const _inlineKeys = {'bold', 'italic', 'underline', 'strike'};

  /// Pages hold only Quire's formatting (docs/design/15 §3): bold, italic,
  /// underline, the five inks, and checklists. Anything else (pasted
  /// headings, links, sizes, other colours or list kinds) is removed.
  void _sanitize() {
    var offset = 0;
    for (final op in _quill.document.toDelta().toList()) {
      final len = op.length ?? 0;
      final attrs = op.attributes;
      if (attrs != null) {
        for (final e in attrs.entries.toList()) {
          final allowed = switch (e.key) {
            'list' => e.value == 'checked' || e.value == 'unchecked',
            'color' => PenInk.values.any((i) => i.key == e.value),
            _ => _inlineKeys.contains(e.key),
          };
          if (allowed) continue;
          final clear = Attribute.fromKeyValue(e.key, null);
          if (clear != null) _quill.formatText(offset, len, clear);
        }
      }
      offset += len;
    }
  }

  /// A checked item is struck through in ink; unchecking lifts the strike.
  void _syncStrikes() {
    _syncingStrikes = true;
    try {
      var offset = 0;
      for (final node in _quill.document.root.children) {
        final lines = node is Block ? node.children : [node];
        for (final line in lines) {
          final len = line.length;
          final list = line.style.attributes[Attribute.list.key]?.value;
          if (list == 'checked' || list == 'unchecked') {
            final struck = line.toDelta().toList().every(
              (op) =>
                  op.data == '\n' ||
                  (op.attributes?[Attribute.strikeThrough.key] == true),
            );
            if (list == 'checked' &&
                !struck &&
                len > 1 &&
                !identical(line, _inking)) {
              _quill.formatText(offset, len - 1, Attribute.strikeThrough);
            } else if (list == 'unchecked' && len > 1) {
              final anyStrike = line.toDelta().toList().any(
                (op) => op.attributes?[Attribute.strikeThrough.key] == true,
              );
              if (anyStrike) {
                _quill.formatText(
                  offset,
                  len - 1,
                  Attribute.clone(Attribute.strikeThrough, null),
                );
              }
            }
          }
          offset += len;
        }
      }
    } finally {
      _syncingStrikes = false;
    }
  }

  /// A box just ticked: its tick and strike are drawn in ink, and the
  /// real strike lands as the drawn one finishes.
  void _inkLine(Node line) {
    if (MediaQuery.disableAnimationsOf(context)) return;
    _inked?.cancel();
    _inking = line;
    // Kept in step with the drawing, even when animations are slowed.
    _inked = Timer(_InkCheckbox.strikeLands * timeDilation, () {
      _inking = null;
      if (!mounted) return;
      _syncStrikes();
      _scheduleSave();
      setState(() {});
    });
  }

  /// Puts the caret after the last word and opens the keyboard.
  void _writeAtEnd() {
    _quill.updateSelection(
      TextSelection.collapsed(offset: _quill.document.length - 1),
      ChangeSource.local,
    );
    _editorFocus.requestFocus();
  }

  void _leave() {
    _save();
    _library.discardIfBlank(widget.pageId);
  }

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    final theme = Theme.of(context);
    final library = ref.watch(libraryProvider);
    final page = library.page(widget.pageId);
    if (page == null || page.locked) {
      _close();
      return const Room();
    }
    final scaler = MediaQuery.textScalerOf(context);
    _rhythm = scaler.scale(18) / 18 * 30;
    final side = math.max(
      10.0,
      (MediaQuery.sizeOf(context).width - _sheetMax) / 2,
    );

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _leave();
      },
      child: Room(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            flexibleSpace: const Room(),
            actions: [
              IconButton(
                tooltip: 'Page menu',
                icon: const Icon(Icons.more_vert),
                onPressed: () {
                  _save();
                  final now = ref.read(libraryProvider).page(widget.pageId);
                  if (now != null) {
                    pageMenu(context, ref, now, inside: true);
                  }
                },
              ),
              const SizedBox(width: 4),
            ],
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(6),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: StitchedThread(seed: 11),
              ),
            ),
          ),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  controller: _scroll,
                  padding: EdgeInsets.fromLTRB(side, 14, side, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (page.tags.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(left: _margin - 14),
                          child: TagTabs(tags: page.tags),
                        ),
                      _Sheet(
                        rhythm: _rhythm,
                        margin: _margin,
                        child: Padding(
                          // The sheet's head: paper above the title.
                          padding: EdgeInsets.only(top: _rhythm * 0.8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: _margin,
                                    child: _DateMargin(
                                      date: page.created,
                                      edited: page.edited,
                                      folio: page.folio,
                                    ),
                                  ),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.only(right: 20),
                                      child: TextField(
                                        controller: _title,
                                        focusNode: _titleFocus,
                                        maxLength: NotePage.maxTitle,
                                        // Wraps, but is one line of text:
                                        // a plain (not multiline) keyboard
                                        // makes Enter move to the body, and
                                        // pasted line breaks become spaces.
                                        maxLines: null,
                                        keyboardType: TextInputType.text,
                                        inputFormatters: [
                                          FilteringTextInputFormatter.deny(
                                            RegExp(r'[\r\n]+'),
                                            replacementString: ' ',
                                          ),
                                        ],
                                        textInputAction: TextInputAction.next,
                                        onSubmitted: (_) =>
                                            _editorFocus.requestFocus(),
                                        style: theme.textTheme.displaySmall!
                                            .copyWith(height: 1.2),
                                        cursorColor: p.ink,
                                        decoration: InputDecoration(
                                          border: InputBorder.none,
                                          isCollapsed: true,
                                          counterText: '',
                                          contentPadding: EdgeInsets.zero,
                                          hintText: dateTitle(page.created),
                                          hintStyle: theme
                                              .textTheme
                                              .displaySmall!
                                              .copyWith(
                                                color: p.inkSoft,
                                                height: 1.2,
                                              ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),
                              // The ruled body: the edited time sits on the
                              // margin's rules like a line of writing.
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: _margin,
                                    child: _EditedMargin(
                                      edited: page.edited,
                                      rhythm: _rhythm,
                                      ruleX: _margin - 8,
                                    ),
                                  ),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.only(right: 20),
                                      child: _Ruled(
                                        rhythm: _rhythm,
                                        color: p.rule,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            _editor(context, p),
                                            // Blank paper after the writing: tap it to keep writing.
                                            GestureDetector(
                                              behavior: HitTestBehavior.opaque,
                                              onTap: _writeAtEnd,
                                              child: SizedBox(
                                                height:
                                                    (MediaQuery.sizeOf(
                                                              context,
                                                            ).height *
                                                            0.75 /
                                                            _rhythm)
                                                        .ceil() *
                                                    _rhythm,
                                                child: Align(
                                                  alignment:
                                                      Alignment.topCenter,
                                                  child: SizedBox(
                                                    height: _rhythm * 2,
                                                    child: Center(
                                                      child: ExcludeSemantics(
                                                        child: Text(
                                                          '❦',
                                                          style: TextStyle(
                                                            fontSize: 22,
                                                            color: p.thread,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_editorFocus.hasFocus) InkStrip(controller: _quill),
            ],
          ),
        ),
      ),
    );
  }

  Widget _editor(BuildContext context, QuirePalette p) {
    // Apply the phone's text size here, once, and size every line to
    // exactly one rule; the editor itself must not scale again.
    final size = MediaQuery.textScalerOf(context).scale(18);
    final body = QuireTheme.caslon(
      size,
      height: _rhythm / size,
    ).copyWith(color: p.ink);
    const none = HorizontalSpacing(0, 0);
    const flat = VerticalSpacing(0, 0);
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
      child: _ChecklistTaps(
        rhythm: _rhythm,
        child: QuillEditor(
          controller: _quill,
          focusNode: _editorFocus,
          scrollController: _scroll,
          config: QuillEditorConfig(
            scrollable: false,
            padding: EdgeInsets.zero,
            placeholder: 'Start writing…',
            // Checklist boxes: built here so each one can speak its item.
            // Experimental in flutter_quill; the package is pinned to the
            // tested version in pubspec.yaml for that reason.
            // ignore: experimental_member_use
            customLeadingBlockBuilder: (node, config) {
              final kind = config.attribute;
              if (kind != Attribute.checked && kind != Attribute.unchecked) {
                return null;
              }
              return _InkCheckbox(
                p: p,
                rhythm: _rhythm,
                checked: config.value,
                inking: identical(node, _inking),
                label: node.toPlainText().trim(),
                onChanged: (checked) {
                  if (checked) {
                    ref.read(hapticsProvider).tick();
                    _inkLine(node);
                  }
                  config.onCheckboxTap(checked);
                },
              );
            },
            textSelectionThemeData: Theme.of(context).textSelectionTheme,
            customStyleBuilder: (attribute) {
              if (attribute.key == Attribute.color.key) {
                return TextStyle(
                  color: PenInk.fromKey(attribute.value as String?).of(p),
                );
              }
              return const TextStyle();
            },
            customStyles: DefaultStyles(
              paragraph: DefaultTextBlockStyle(body, none, flat, flat, null),
              placeHolder: DefaultTextBlockStyle(
                body.copyWith(color: p.inkSoft),
                none,
                flat,
                flat,
                null,
              ),
              bold: const TextStyle(fontWeight: FontWeight.w700),
              italic: const TextStyle(fontStyle: FontStyle.italic),
              underline: TextStyle(
                decoration: TextDecoration.underline,
                decorationColor: p.ink,
              ),
              strikeThrough: TextStyle(
                color: p.inkSoft,
                decoration: TextDecoration.lineThrough,
                decorationColor: p.ink,
                decorationThickness: 1.6,
              ),
              lists: DefaultListBlockStyle(
                body,
                none,
                // A blank ruled line before each list item. (Checked and
                // unchecked runs are separate blocks, so no bottom spacing.)
                VerticalSpacing(_rhythm, 0),
                VerticalSpacing(_rhythm, 0),
                null,
                null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Day as a large numeral over its month: the diary's margin.
class _DateMargin extends StatelessWidget {
  const _DateMargin({required this.date, required this.edited, this.folio});

  final DateTime date;
  final DateTime edited;

  /// Its number in its notebook.
  final int? folio;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    return Semantics(
      label:
          '${folio == null ? '' : 'Folio $folio. '}'
          'Written ${weekdayName(date)}, ${date.day} ${monthName(date)}, '
          '${editedLabel(edited)}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 3, right: 10),
        child: Column(
          children: [
            if (folio != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  'f.$folio',
                  style: QuireTheme.caslon(
                    13,
                    italic: true,
                    height: 1.2,
                  ).copyWith(color: p.inkSoft),
                ),
              ),
            Text(
              '${date.day}',
              style: QuireTheme.caslon(
                28,
                weight: 600,
                height: 1,
              ).copyWith(color: p.ink),
            ),
            Text(
              monthName(date).substring(0, 3),
              style: QuireTheme.caslon(
                14,
                italic: true,
                height: 1.4,
              ).copyWith(color: p.inkSoft),
            ),
          ],
        ),
      ),
    );
  }
}

/// The page itself: raised paper, 30px ruling under each line of writing,
/// and the faded-rose margin rule.
class _Sheet extends StatelessWidget {
  const _Sheet({
    required this.rhythm,
    required this.margin,
    required this.child,
  });

  final double rhythm;
  final double margin;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: MediaQuery.sizeOf(context).height * 0.8,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: p.paperRaised,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
          boxShadow: [
            BoxShadow(
              color: p.shadow,
              offset: const Offset(0, 1),
              blurRadius: 2,
            ),
            BoxShadow(
              color: p.shadow.withValues(alpha: p.shadow.a * 0.4),
              offset: const Offset(0, 6),
              blurRadius: 14,
            ),
          ],
        ),
        child: CustomPaint(
          painter: _Ruling(
            rule: p.rule,
            margin: p.marginLine,
            rhythm: rhythm,
            marginX: margin - 8,
          ),
          child: child,
        ),
      ),
    );
  }
}

class _Ruling extends CustomPainter {
  _Ruling({
    required this.rule,
    required this.margin,
    required this.rhythm,
    required this.marginX,
  });

  final Color rule;
  final Color margin;
  final double rhythm;
  final double marginX;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawLine(
      Offset(marginX, 0),
      Offset(marginX, size.height),
      Paint()
        ..color = margin
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(_Ruling old) =>
      old.rule != rule || old.margin != margin || old.rhythm != rhythm;
}

/// A small square box drawn in ink; checked shows an ink tick. Each
/// checklist line has a blank ruled line above it, and the target reaches
/// up into it, so the box is a full ~48dp target that never overlaps the
/// item above.
///
/// Just ticked ([inking]), the tick is drawn with the pen and then a
/// stroke runs left to right through the item's words, where the real
/// strike lands.
class _InkCheckbox extends StatefulWidget {
  const _InkCheckbox({
    required this.p,
    required this.rhythm,
    required this.checked,
    required this.inking,
    required this.label,
    required this.onChanged,
  });

  final QuirePalette p;
  final double rhythm;
  final bool checked;
  final bool inking;
  final String label;
  final ValueChanged<bool> onChanged;

  /// The whole drawing: tick, then strike, then the drawn strike giving
  /// way to the real one.
  static const _drawing = Duration(milliseconds: 420);

  /// When the drawn strike reaches the end of the words.
  static const _strikeEnds = 0.85;
  static final strikeLands = _drawing * _strikeEnds;

  @override
  State<_InkCheckbox> createState() => _InkCheckboxState();
}

class _InkCheckboxState extends State<_InkCheckbox>
    with SingleTickerProviderStateMixin {
  late final _pen = AnimationController(
    vsync: this,
    duration: _InkCheckbox._drawing,
    value: 1,
  );

  @override
  void initState() {
    super.initState();
    if (widget.inking) _pen.forward(from: 0);
  }

  @override
  void didUpdateWidget(_InkCheckbox old) {
    super.didUpdateWidget(old);
    if (widget.inking && !old.inking) _pen.forward(from: 0);
  }

  @override
  void dispose() {
    _pen.dispose();
    super.dispose();
  }

  /// The item's words, line by line, in this box's coordinates.
  List<Rect> _words() {
    final me = context.findRenderObject();
    final line = me?.parent;
    if (me is! RenderBox || line == null) return const [];
    RenderParagraph? words;
    void find(RenderObject o) {
      if (words != null || identical(o, me)) return;
      if (o is RenderParagraph) {
        words = o;
      } else {
        o.visitChildren(find);
      }
    }

    line.visitChildren(find);
    final body = words;
    if (body == null || !body.attached) return const [];
    final text = body.text.toPlainText();
    final toMe = body.getTransformTo(me);
    final rows = <double, Rect>{};
    // Word runs only, so the stroke stops at the last letter of each line
    // rather than at the space where it wraps.
    for (final run in RegExp(r'\S+').allMatches(text)) {
      for (final b in body.getBoxesForSelection(
        TextSelection(baseOffset: run.start, extentOffset: run.end),
      )) {
        final r = MatrixUtils.transformRect(toMe, b.toRect());
        final key = r.top.roundToDouble();
        rows[key] = rows[key]?.expandToInclude(r) ?? r;
      }
    }
    return rows.values.toList()..sort((a, b) => a.top.compareTo(b.top));
  }

  @override
  Widget build(BuildContext context) {
    final rhythm = widget.rhythm;
    void toggle() => widget.onChanged(!widget.checked);
    // The wider target must be the outermost render object: the editor
    // hit-tests this widget directly, and inner wrappers reject taps
    // outside their own bounds.
    return _GenerousHit(
      slop: EdgeInsets.fromLTRB(9, rhythm * 0.6, 9, 0),
      onTap: toggle,
      child: Semantics(
        checked: widget.checked,
        label: widget.label.isEmpty ? 'Checklist item' : widget.label,
        onTap: toggle,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: toggle,
          child: AnimatedBuilder(
            animation: _pen,
            builder: (context, _) => CustomPaint(
              foregroundPainter: widget.checked && _pen.value < 1
                  ? _StrikePainter(
                      ink: widget.p.ink,
                      t: _pen.value,
                      words: _words,
                    )
                  : null,
              child: SizedBox(
                width: rhythm,
                height: rhythm,
                child: Center(
                  child: CustomPaint(
                    size: Size.square(rhythm * 0.57),
                    painter: _BoxPainter(
                      widget.p.ink,
                      widget.checked,
                      tick: Curves.easeOut.transform(
                        (_pen.value / 0.35).clamp(0.0, 1.0),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BoxPainter extends CustomPainter {
  _BoxPainter(this.ink, this.checked, {this.tick = 1});

  final Color ink;
  final bool checked;

  /// How much of the tick is drawn.
  final double tick;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(2)),
      pen,
    );
    if (checked && tick > 0) {
      final mark = Path()
        ..moveTo(size.width * 0.2, size.height * 0.55)
        ..lineTo(size.width * 0.42, size.height * 0.76)
        ..lineTo(size.width * 0.84, size.height * 0.24);
      final drawn = tick >= 1 ? mark : _partOf(mark, tick);
      canvas.drawPath(drawn, pen..strokeWidth = 1.9);
    }
  }

  @override
  bool shouldRepaint(_BoxPainter old) =>
      old.ink != ink || old.checked != checked || old.tick != tick;
}

/// The first [share] of [path], as a pen would have drawn it so far.
Path _partOf(Path path, double share) {
  final out = Path();
  final metrics = path.computeMetrics().toList();
  var left = metrics.fold(0.0, (a, m) => a + m.length) * share;
  for (final m in metrics) {
    if (left <= 0) break;
    out.addPath(m.extractPath(0, math.min(left, m.length)), Offset.zero);
    left -= m.length;
  }
  return out;
}

/// The strike drawn through a just-ticked item, left to right across each
/// line of its words, then fading as the real strike takes its place.
class _StrikePainter extends CustomPainter {
  _StrikePainter({required this.ink, required this.t, required this.words});

  final Color ink;
  final double t;

  /// Read while painting, once the line is laid out.
  final List<Rect> Function() words;

  /// Where the strike crosses a line of words, from its top.
  static const _strikeAt = 0.55;

  @override
  void paint(Canvas canvas, Size size) {
    const start = 0.3, end = _InkCheckbox._strikeEnds;
    final drawn = Curves.easeInOut.transform(
      ((t - start) / (end - start)).clamp(0.0, 1.0),
    );
    if (drawn <= 0) return;
    final fade = ((t - end) / (1 - end)).clamp(0.0, 1.0);
    final pen = Paint()
      ..color = ink.withValues(alpha: ink.a * (1 - fade))
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    final rows = words();
    var left = rows.fold(0.0, (a, r) => a + r.width) * drawn;
    for (final r in rows) {
      if (left <= 0) break;
      final y = r.top + r.height * _strikeAt;
      canvas.drawLine(
        Offset(r.left, y),
        Offset(r.left + math.min(left, r.width), y),
        pen,
      );
      left -= r.width;
    }
  }

  @override
  bool shouldRepaint(_StrikePainter old) => old.t != t || old.ink != ink;
}

/// Ruled lines on the rhythm, under each line of writing. The page's head
/// (title and date) stays unruled, like a ledger.
class _Ruled extends StatelessWidget {
  const _Ruled({
    required this.rhythm,
    required this.color,
    required this.child,
  });

  final double rhythm;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _Lines(rhythm, color), child: child);
}

class _Lines extends CustomPainter {
  _Lines(this.rhythm, this.color);

  final double rhythm;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = color
      ..strokeWidth = 1;
    // Lines run across the margin too, as on ruled paper.
    for (var y = rhythm - 1; y < size.height; y += rhythm) {
      // From the sheet's left edge (margin column is 56) to its right edge.
      canvas.drawLine(Offset(-56, y), Offset(size.width + 20, y), line);
    }
  }

  @override
  bool shouldRepaint(_Lines old) => old.rhythm != rhythm || old.color != color;
}

/// Accepts taps within [slop] beyond its child's edges, without changing
/// layout.
class _GenerousHit extends SingleChildRenderObjectWidget {
  const _GenerousHit({required this.slop, required this.onTap, super.child});

  final EdgeInsets slop;
  final VoidCallback onTap;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderGenerousHit(slop, onTap);

  @override
  void updateRenderObject(BuildContext context, _RenderGenerousHit r) => r
    ..slop = slop
    ..onTap = onTap;
}

class _RenderGenerousHit extends RenderProxyBox {
  _RenderGenerousHit(this.slop, this.onTap);

  EdgeInsets slop;
  VoidCallback onTap;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final area = slop.inflateRect(Offset.zero & size);
    if (!area.contains(position)) return false;
    final inside = Offset(
      position.dx.clamp(0, size.width),
      position.dy.clamp(0, size.height),
    );
    if (hitTestChildren(result, position: inside)) {
      result.add(BoxHitTestEntry(this, position));
      return true;
    }
    return false;
  }
}

/// "edited" and the time, set on the margin's ruling like writing, kept
/// clear of the sheet edge and the margin rule at any text size.
class _EditedMargin extends StatelessWidget {
  const _EditedMargin({
    required this.edited,
    required this.rhythm,
    required this.ruleX,
  });

  final DateTime edited;
  final double rhythm;
  final double ruleX;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    const clear = 4.0;
    final size = MediaQuery.textScalerOf(context).scale(12);
    Widget line(String text) => SizedBox(
      height: rhythm,
      child: Padding(
        padding: EdgeInsets.only(left: clear, right: _sideRoom(clear)),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            textScaler: TextScaler.noScaling,
            style: QuireTheme.caslon(
              size,
              italic: true,
              height: rhythm / size,
            ).copyWith(color: p.inkSoft),
          ),
        ),
      ),
    );
    return ExcludeSemantics(
      child: Column(children: [line('edited'), line(editedShort(edited))]),
    );
  }

  /// Room between the text and the margin rule, inside the 56dp column.
  double _sideRoom(double clear) => 56 - ruleX + clear;
}

/// Taps in the checkbox column belong to the nearest box: on its line, just
/// below it, or in the blank ruled line above it. The editor would
/// otherwise take taps in that blank line (for a list's first item it is
/// block padding, outside every line), so this layer finds the box and
/// toggles it, and the editor never sees the tap.
class _ChecklistTaps extends SingleChildRenderObjectWidget {
  const _ChecklistTaps({required this.rhythm, super.child});

  final double rhythm;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderChecklistTaps(rhythm);

  @override
  void updateRenderObject(BuildContext context, _RenderChecklistTaps r) =>
      r.rhythm = rhythm;
}

class _RenderChecklistTaps extends RenderProxyBox {
  _RenderChecklistTaps(this.rhythm);

  double rhythm;
  _RenderGenerousHit? _target;
  Offset? _down;

  _RenderGenerousHit? _boxNear(Offset position) {
    // Nearest first: on the line, a little above the box (the tap was just
    // below it), then the box under a blank ruled line.
    for (final dy in [0.0, -9.0, rhythm * 0.6]) {
      final probe = BoxHitTestResult();
      child!.hitTest(probe, position: position + Offset(0, dy));
      for (final entry in probe.path) {
        if (entry.target is _RenderGenerousHit) {
          return entry.target as _RenderGenerousHit;
        }
      }
    }
    return null;
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position)) return false;
    if (position.dx <= rhythm * 1.2) {
      final box = _boxNear(position);
      if (box != null) {
        _target = box;
        result.add(BoxHitTestEntry(this, position));
        return true;
      }
    }
    return super.hitTest(result, position: position);
  }

  @override
  void handleEvent(PointerEvent event, covariant BoxHitTestEntry entry) {
    if (event is PointerDownEvent) {
      _down = event.position;
    } else if (event is PointerUpEvent) {
      final down = _down;
      final target = _target;
      _down = null;
      if (down != null &&
          target != null &&
          (event.position - down).distance < kTouchSlop) {
        target.onTap();
      }
    } else if (event is PointerCancelEvent) {
      _down = null;
    }
  }
}
