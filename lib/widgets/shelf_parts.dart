import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../theme/quire_palette.dart';
import '../theme/quire_theme.dart';
import 'book_objects.dart';

/// A shelf board in depth, seen as the books are: from slightly above and
/// to the right, so going back into the case moves up [depth] and right
/// [slant]. Its top surface is a parallelogram running back, then its
/// front edge, then the shadow it casts. A free-standing board ([endCap])
/// also shows its right end. Things stand on the top surface.
class ShelfBoard extends StatelessWidget {
  const ShelfBoard({super.key, this.endCap = false});

  /// How far the top surface rises as it runs back.
  static const depth = 9.0;

  /// How far it shifts right as it runs back (the books' 5 : 9).
  static const slant = 5.0;

  /// The front edge.
  static const front = 9.0;

  final bool endCap;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: depth + front,
      child: CustomPaint(
        painter: _BoardPainter(QuirePalette.of(context), endCap: endCap),
        size: Size.infinite,
      ),
    ),
  );
}

class _BoardPainter extends CustomPainter {
  _BoardPainter(this.p, {required this.endCap});

  final QuirePalette p;
  final bool endCap;

  @override
  void paint(Canvas canvas, Size size) {
    const d = ShelfBoard.depth;
    const s = ShelfBoard.slant;
    const f = ShelfBoard.front;
    final w = size.width;

    // The shadow it casts on what is below.
    canvas.drawRect(
      Rect.fromLTWH(2, d + f - 2, w, 6),
      Paint()
        ..color = p.shadow
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    // Top surface: darker at the back, catching the light at the lip.
    final top = Path()
      ..moveTo(0, d)
      ..lineTo(w, d)
      ..lineTo(w + s, 0)
      ..lineTo(s, 0)
      ..close();
    canvas.drawPath(
      top,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(p.shelf, p.shelfEdge, 0.55)!,
            Color.lerp(p.shelf, Colors.white, 0.14)!,
          ],
        ).createShader(const Rect.fromLTWH(0, 0, 1, d)),
    );

    // Its right end, when nothing hides it.
    if (endCap) {
      canvas.drawPath(
        Path()
          ..moveTo(w, d)
          ..lineTo(w + s, 0)
          ..lineTo(w + s, f)
          ..lineTo(w, d + f)
          ..close(),
        Paint()..color = Color.lerp(p.shelfEdge, Colors.black, 0.12)!,
      );
    }

    // Front edge, with its darker underside.
    canvas.drawRect(Rect.fromLTWH(0, d, w, f), Paint()..color = p.shelf);
    canvas.drawRect(
      Rect.fromLTWH(0, d + f - 3, w, 3),
      Paint()..color = p.shelfEdge,
    );
    // The arris where top meets front catches the light.
    canvas.drawLine(
      const Offset(0, d + 0.5),
      Offset(w, d + 0.5),
      Paint()
        ..color = Color.lerp(p.shelf, Colors.white, 0.3)!
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_BoardPainter old) => old.p != p || old.endCap != endCap;
}

/// A loose page on the desk: raised paper, tag tabs on its top edge, title,
/// italic date, and a seal or pin.
class DeskSheet extends StatelessWidget {
  const DeskSheet({
    super.key,
    required this.title,
    required this.date,
    this.tags = const [],
    this.sealed = false,
    this.pinned = false,
    this.tuck = 0,
    this.selected = false,
    this.onTap,
    this.onHold,
  });

  final String title;
  final String date;
  final List<TagTabData> tags;
  final bool sealed;
  final bool pinned;

  /// Blank ruled paper below the text, for the next sheet in a stack to
  /// lie over.
  final double tuck;

  /// Chosen in Select mode: a brass frame.
  final bool selected;
  final VoidCallback? onTap;

  /// The hold menu, offered to TalkBack (the hold gesture itself belongs to
  /// whatever wraps the sheet).
  final VoidCallback? onHold;

  /// Margin column on the left, padding on the right, room for a seal.
  static const _textLeft = 30.0;
  static const _textRight = 16.0;
  static const _sealRoom = 12.0 + 30.0;

  /// The narrowest a pinned sheet shows when another lies over it: room
  /// for its pin, a word of its title and its date, and a full touch
  /// target.
  static const _narrowest = 88.0;

  // The ruling follows the phone's text size, and each line of text is
  // sized to exactly one rule, so words always sit on the lines.
  static double _rhythm(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(18) / 18 * 30;

  static TextStyle _titleStyle(BuildContext context) {
    final size = MediaQuery.textScalerOf(context).scale(18);
    return Theme.of(context).textTheme.titleMedium!.copyWith(
      fontSize: size,
      height: _rhythm(context) / size,
    );
  }

  static TextStyle _dateStyle(BuildContext context) {
    final size = MediaQuery.textScalerOf(context).scale(14);
    return Theme.of(context).textTheme.labelSmall!.copyWith(
      color: QuirePalette.of(context).inkSoft,
      fontSize: size,
      height: _rhythm(context) / size,
    );
  }

  /// How much of a pinned sheet [width] wide must show for its title,
  /// date and seal to be read when the next sheet lies over the rest.
  static double stripWidth(
    BuildContext context, {
    required String title,
    required String date,
    required bool sealed,
    required double width,
  }) {
    final room = width - _textLeft - _textRight - (sealed ? _sealRoom : 0);
    double measure(String text, TextStyle style, int lines) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        maxLines: lines,
        ellipsis: '…',
        textDirection: TextDirection.ltr,
        textScaler: TextScaler.noScaling,
      )..layout(maxWidth: room);
      final w = painter.width;
      painter.dispose();
      return w;
    }

    final words = math.max(
      measure(title, _titleStyle(context), 2),
      measure(date, _dateStyle(context), 1),
    );
    return (_textLeft + words + (sealed ? _sealRoom : 0) + 14).clamp(
      _narrowest,
      width,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    final rhythm = _rhythm(context);
    return Semantics(
      button: true,
      excludeSemantics: true,
      selected: selected,
      // Explicit actions: pinned sheets overlap, so a tap at the middle of
      // this one could land on the next.
      onTap: onTap,
      onLongPress: onHold,
      label: [
        title,
        'loose page',
        if (sealed) 'sealed',
        if (pinned) 'pinned',
        'edited $date',
        if (tags.isNotEmpty) 'tagged ${tags.map((t) => t.name).join(', ')}',
      ].join(', '),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (tags.isNotEmpty) TagTabs(tags: tags),
          Stack(
            clipBehavior: Clip.none,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  boxShadow: [
                    BoxShadow(
                      color: p.shadow,
                      offset: const Offset(0, 1),
                      blurRadius: 1.5,
                    ),
                    BoxShadow(
                      color: p.shadow.withValues(alpha: p.shadow.a * 0.45),
                      offset: const Offset(1, 5),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: Material(
                  color: p.paperRaised,
                  borderRadius: BorderRadius.circular(2),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onTap,
                    child: CustomPaint(
                      painter: _SheetRules(p.rule, p.marginLine, rhythm),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          _textLeft,
                          5,
                          _textRight,
                          3 + tuck,
                        ),
                        child: Row(
                          children: [
                            // Pinned sheets overlap side by side, so a seal
                            // follows the title rather than the far edge.
                            Flexible(
                              fit: pinned ? FlexFit.loose : FlexFit.tight,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    textScaler: TextScaler.noScaling,
                                    style: _titleStyle(context),
                                  ),
                                  Text(
                                    date,
                                    textScaler: TextScaler.noScaling,
                                    style: _dateStyle(context),
                                  ),
                                ],
                              ),
                            ),
                            if (sealed) ...[
                              const SizedBox(width: 12),
                              const WaxSeal(size: 30, semanticLabel: null),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (selected)
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2),
                        border: Border.all(color: p.brass, width: 2.5),
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 3),
                          child: Icon(
                            Icons.check_circle,
                            size: 15,
                            color: p.brass,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              // Pinned through its top left corner, so the pin shows
              // even with the next pinned sheet lying over the rest.
              if (pinned)
                const Positioned(left: 5, top: 7, child: Pin(size: 16)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Faint ruling and the faded-rose margin line on a desk sheet.
class _SheetRules extends CustomPainter {
  _SheetRules(this.rule, this.margin, this.rhythm);

  final Color rule;
  final Color margin;
  final double rhythm;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = rule
      ..strokeWidth = 1;
    for (var y = rhythm; y < size.height; y += rhythm) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
    canvas.drawLine(
      const Offset(18, 0),
      Offset(18, size.height),
      Paint()
        ..color = margin
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(_SheetRules old) =>
      old.rule != rule || old.margin != margin || old.rhythm != rhythm;
}

/// The desk below the shelves: its own surface with a front lip, where loose
/// pages lie as a casual, overlapping stack: newest first, each a little
/// turned and shifted.
class Desk extends StatelessWidget {
  const Desk({super.key, required this.sheets, this.footer});

  /// Builders for sheets from newest to oldest; each gets its tuck.
  final List<Widget Function(double tuck)> sheets;
  final Widget? footer;

  /// How far each sheet lies over the blank foot of the one before it.
  static const overlap = 22.0;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    final children = <Widget>[];
    // Each sheet lies over the blank foot of the one above it, so its tabs
    // peek over that edge and no title is ever covered.
    for (var i = 0; i < sheets.length; i++) {
      final rnd = math.Random(i * 7919 + 17);
      final shift = rnd.nextDouble() * 24;
      final turn =
          (rnd.nextDouble() * 1.0 + 0.4) *
          (rnd.nextBool() ? 1 : -1) *
          math.pi /
          180;
      children.add(
        _StackSlot(
          index: i,
          child: Padding(
            padding: EdgeInsets.only(left: shift, right: 24 - shift),
            child: Transform.rotate(
              angle: turn,
              child: sheets[i](i == sheets.length - 1 ? 0 : overlap),
            ),
          ),
        ),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.desk,
        border: Border(top: BorderSide(color: p.deskLip, width: 5)),
        boxShadow: [
          BoxShadow(
            color: p.shadow,
            offset: const Offset(0, -2),
            blurRadius: 6,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 26, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _OverlapColumn(overlap: overlap, children: children),
            ?footer,
          ],
        ),
      ),
    );
  }
}

class _StackSlot extends ParentDataWidget<_OverlapParentData> {
  const _StackSlot({required this.index, required super.child});

  final int index;

  @override
  void applyParentData(RenderObject renderObject) {
    final data = renderObject.parentData! as _OverlapParentData;
    if (data.index != index) {
      data.index = index;
      final parent = renderObject.parent;
      if (parent is RenderObject) parent.markNeedsLayout();
    }
  }

  @override
  Type get debugTypicalAncestorWidgetClass => _OverlapColumn;
}

class _OverlapParentData extends ContainerBoxParentData<RenderBox> {
  int index = 0;
}

/// Lays children top to bottom by [_StackSlot.index], each overlapping the
/// one above by [overlap], while painting and hit-testing in child order,
/// so the newest sheet lies on top.
class _OverlapColumn extends MultiChildRenderObjectWidget {
  const _OverlapColumn({required this.overlap, super.children});

  final double overlap;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderOverlapColumn(overlap);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderOverlapColumn renderObject,
  ) => renderObject.overlap = overlap;
}

class _RenderOverlapColumn extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _OverlapParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _OverlapParentData> {
  _RenderOverlapColumn(this._overlap);

  double _overlap;
  set overlap(double v) {
    if (v == _overlap) return;
    _overlap = v;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _OverlapParentData) {
      child.parentData = _OverlapParentData();
    }
  }

  @override
  void performLayout() {
    final kids = <RenderBox>[];
    var child = firstChild;
    while (child != null) {
      kids.add(child);
      child = childAfter(child);
    }
    int indexOf(RenderBox b) => (b.parentData! as _OverlapParentData).index;
    kids.sort((a, b) => indexOf(a).compareTo(indexOf(b)));
    var y = 0.0;
    for (var i = 0; i < kids.length; i++) {
      final kid = kids[i];
      kid.layout(
        BoxConstraints.tightFor(width: constraints.maxWidth),
        parentUsesSize: true,
      );
      (kid.parentData! as _OverlapParentData).offset = Offset(0, y);
      y += kid.size.height - (i == kids.length - 1 ? 0 : _overlap);
    }
    size = constraints.constrain(Size(constraints.maxWidth, y));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// The new-page control: a grosgrain ribbon hanging from the bottom edge of
/// the screen, as if marking the next blank page. Tap it or pull it up. It
/// takes the FAB's place and role.
class RibbonButton extends StatelessWidget {
  const RibbonButton({
    super.key,
    required this.onPressed,
    this.label = 'New page or notebook',
  });

  final VoidCallback onPressed;

  /// What it makes, for TalkBack and the tooltip.
  final String label;

  static const width = 54.0;
  static const visible = 96.0;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    final inset = MediaQuery.paddingOf(context).bottom;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onPressed,
      child: Tooltip(
        message: label,
        child: GestureDetector(
          onVerticalDragEnd: (d) {
            if ((d.primaryVelocity ?? 0) < -200) onPressed();
          },
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onPressed,
              customBorder: const _RibbonShape(),
              child: Ink(
                width: width,
                // Runs all the way to the physical bottom edge.
                height: visible + inset,
                decoration: ShapeDecoration(
                  color: p.brass,
                  shape: const _RibbonShape(),
                  shadows: [
                    BoxShadow(
                      color: p.shadow,
                      offset: const Offset(-1, 2),
                      blurRadius: 7,
                    ),
                  ],
                ),
                child: CustomPaint(
                  painter: _Grosgrain(),
                  child: Padding(
                    padding: EdgeInsets.only(top: 22, bottom: inset),
                    child: Column(
                      children: [
                        Icon(Icons.add, color: p.onBrass, size: 28),
                        // At large text the word would crowd the ribbon;
                        // the "+" and the spoken label carry it alone.
                        if (MediaQuery.textScalerOf(context).scale(19) <= 22)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              'New',
                              style: QuireTheme.caslon(
                                19,
                                weight: 700,
                                height: 1.1,
                              ).copyWith(color: p.onBrass),
                            ),
                          ),
                      ],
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

/// Grosgrain: fine horizontal ribs and a soft satin sheen down the ribbon.
class _Grosgrain extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.save();
    canvas.clipPath(const _RibbonShape().getOuterPath(rect));
    final rib = Paint()
      ..color = Colors.black.withValues(alpha: 0.07)
      ..strokeWidth = 0.8;
    for (var y = 0.0; y < size.height; y += 2.2) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), rib);
    }
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.black.withValues(alpha: 0.16),
            Colors.white.withValues(alpha: 0.12),
            Colors.white.withValues(alpha: 0),
            Colors.black.withValues(alpha: 0.14),
          ],
          stops: const [0, 0.38, 0.62, 1],
        ).createShader(rect),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Grosgrain old) => false;
}

/// A ribbon end with a swallowtail notch cut into its top.
class _RibbonShape extends ShapeBorder {
  const _RibbonShape();

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => Path()
    ..moveTo(rect.left, rect.top)
    ..lineTo(rect.center.dx, rect.top + 14)
    ..lineTo(rect.right, rect.top)
    ..lineTo(rect.right, rect.bottom)
    ..lineTo(rect.left, rect.bottom)
    ..close();

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;
}
