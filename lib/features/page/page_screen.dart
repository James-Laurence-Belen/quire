import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/library.dart';
import '../../theme/quire_palette.dart';
import '../../theme/quire_theme.dart';
import '../../widgets/book_objects.dart';
import '../../widgets/room.dart';
import 'ink_strip.dart';

/// One page: a single ruled sheet. Title first, then the body on the 30px
/// ruling, closed by the end mark (docs/design/09 W7).
class PageScreen extends ConsumerStatefulWidget {
  const PageScreen({super.key, required this.pageId});

  final String pageId;

  @override
  ConsumerState<PageScreen> createState() => _PageScreenState();
}

class _PageScreenState extends ConsumerState<PageScreen> {
  /// The writing rhythm: 30px at normal text size, growing with the
  /// phone's text size so words always sit on the ruling.
  double _rhythm = 30;
  static const _margin = 56.0;

  late final Library _library;
  late final QuillController _quill;
  late final TextEditingController _title;
  final _editorFocus = FocusNode();
  final _scroll = ScrollController();
  StreamSubscription<DocChange>? _changes;
  Timer? _debounce;
  var _syncingStrikes = false;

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
    // Strike any items already checked before listening for edits.
    _syncStrikes();
    _changes = _quill.document.changes.listen((_) {
      if (_syncingStrikes) return;
      _syncStrikes();
      _scheduleSave();
    });
    _title.addListener(_scheduleSave);
    _editorFocus.addListener(() => setState(() {}));
    if (page.isBlank) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _titleFocus.requestFocus(),
      );
    }
  }

  final _titleFocus = FocusNode();

  @override
  void dispose() {
    _debounce?.cancel();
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
      title: _title.text.trim(),
      body: _quill.document.toDelta().toJson().cast<Map<String, dynamic>>(),
    );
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
            if (list == 'checked' && !struck && len > 1) {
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
    final page = ref.watch(libraryProvider).page(widget.pageId);
    if (page == null) return const SizedBox.shrink();
    final scaler = MediaQuery.textScalerOf(context);
    _rhythm = scaler.scale(18) / 18 * 30;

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
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      const SnackBar(
                        content: Text('Pin, tags and seals are coming soon.'),
                      ),
                    );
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
                  padding: const EdgeInsets.fromLTRB(10, 14, 10, 0),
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
                                    ),
                                  ),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.only(right: 20),
                                      child: TextField(
                                        controller: _title,
                                        focusNode: _titleFocus,
                                        maxLength: 120,
                                        maxLines: null,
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
      child: QuillEditor(
        controller: _quill,
        focusNode: _editorFocus,
        scrollController: _scroll,
        config: QuillEditorConfig(
          scrollable: false,
          padding: EdgeInsets.zero,
          placeholder: 'Start writing…',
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
              flat,
              flat,
              null,
              _InkCheckbox(p, _rhythm),
            ),
          ),
        ),
      ),
    );
  }
}

/// Day as a large numeral over its month: the diary's margin.
class _DateMargin extends StatelessWidget {
  const _DateMargin({required this.date, required this.edited});

  final DateTime date;
  final DateTime edited;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    return Semantics(
      label:
          'Written ${weekdayName(date)}, ${date.day} ${monthName(date)}, '
          '${editedLabel(edited)}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 3, right: 10),
        child: Column(
          children: [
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

/// A small square box drawn in ink; checked shows an ink tick.
class _InkCheckbox implements QuillCheckboxBuilder {
  const _InkCheckbox(this.p, this.rhythm);

  final QuirePalette p;
  final double rhythm;

  @override
  Widget build({
    required BuildContext context,
    required bool isChecked,
    required ValueChanged<bool> onChanged,
  }) {
    return Semantics(
      checked: isChecked,
      label: 'Checklist item',
      child: _GenerousHit(
        // The box stays in its slot; taps a little around it still count,
        // so the target is about 48dp.
        slop: 9,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged(!isChecked),
          child: SizedBox(
            width: rhythm,
            height: rhythm,
            child: Center(
              child: CustomPaint(
                size: Size.square(rhythm * 0.57),
                painter: _BoxPainter(p.ink, isChecked),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BoxPainter extends CustomPainter {
  _BoxPainter(this.ink, this.checked);

  final Color ink;
  final bool checked;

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
    if (checked) {
      final tick = Path()
        ..moveTo(size.width * 0.2, size.height * 0.55)
        ..lineTo(size.width * 0.42, size.height * 0.76)
        ..lineTo(size.width * 0.84, size.height * 0.24);
      canvas.drawPath(tick, pen..strokeWidth = 1.9);
    }
  }

  @override
  bool shouldRepaint(_BoxPainter old) =>
      old.ink != ink || old.checked != checked;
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

/// Accepts taps up to [slop] beyond its child's edges, without changing
/// layout.
class _GenerousHit extends SingleChildRenderObjectWidget {
  const _GenerousHit({required this.slop, super.child});

  final double slop;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderGenerousHit(slop);

  @override
  void updateRenderObject(BuildContext context, _RenderGenerousHit r) =>
      r.slop = slop;
}

class _RenderGenerousHit extends RenderProxyBox {
  _RenderGenerousHit(this.slop);

  double slop;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final area = (Offset.zero & size).inflate(slop);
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
          alignment: Alignment.center,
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
