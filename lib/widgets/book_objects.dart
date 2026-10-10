import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/quire_palette.dart';
import '../theme/quire_theme.dart';

/// Roman numerals for page counts (docs/design/06 §5). Screen readers get
/// the plain number from the owning widget's semantics label.
String roman(int n) {
  if (n <= 0) return '';
  const values = [1000, 900, 500, 400, 100, 90, 50, 40, 10, 9, 5, 4, 1];
  const glyphs = [
    'M',
    'CM',
    'D',
    'CD',
    'C',
    'XC',
    'L',
    'XL',
    'X',
    'IX',
    'V',
    'IV',
    'I',
  ];
  final out = StringBuffer();
  var rest = n;
  for (var i = 0; i < values.length; i++) {
    while (rest >= values[i]) {
      out.write(glyphs[i]);
      rest -= values[i];
    }
  }
  return out.toString();
}

/// The wax seal with a pressed "Q": the logo, and the mark of every
/// sealed item. Never a perfect circle.
class WaxSeal extends StatelessWidget {
  const WaxSeal({super.key, this.size = 26, this.semanticLabel = 'Sealed'});

  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    final paint = CustomPaint(
      size: Size.square(size),
      painter: _WaxSealPainter(p.seal, p.sealInk),
    );
    return semanticLabel == null
        ? ExcludeSemantics(child: paint)
        : Semantics(label: semanticLabel, child: paint);
  }
}

class _WaxSealPainter extends CustomPainter {
  _WaxSealPainter(this.wax, this.letter);

  final Color wax;
  final Color letter;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 28);
    final blob = Path()
      ..moveTo(14, 1.5)
      ..cubicTo(17.5, 1.2, 19.6, 3.4, 22, 4.6)
      ..cubicTo(25, 6.2, 26.6, 9, 26.4, 12.6)
      ..cubicTo(26.9, 15.8, 26.2, 19, 24, 21.6)
      ..cubicTo(21.8, 24.6, 18.6, 26.6, 14.6, 26.5)
      ..cubicTo(10.8, 26.9, 7.4, 25.6, 5, 23)
      ..cubicTo(2.4, 20.6, 1.3, 17.2, 1.6, 13.6)
      ..cubicTo(1.4, 9.8, 2.8, 6.6, 5.6, 4.4)
      ..cubicTo(7.9, 2.6, 10.6, 1.6, 14, 1.5)
      ..close();
    // Wax stands slightly proud of the surface it's poured on.
    canvas.drawShadow(blob, Colors.black, 1.6, false);
    canvas.drawPath(blob, Paint()..color = wax);
    // The die's pressed ring, catching a little light on its lower edge.
    canvas.drawCircle(
      const Offset(14, 14),
      8.4,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = Colors.black.withValues(alpha: 0.32),
    );
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(14, 14.6), radius: 8.4),
      0.4,
      2.3,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7
        ..color = Colors.white.withValues(alpha: 0.18),
    );
    final q = TextPainter(
      text: TextSpan(
        text: 'Q',
        style: QuireTheme.caslon(12, weight: 700).copyWith(color: letter),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    q.paint(canvas, Offset(14 - q.width / 2, 14 - q.height / 2));
  }

  @override
  bool shouldRepaint(_WaxSealPainter old) =>
      old.wax != wax || old.letter != letter;
}

/// Brass drawing pin pressed into the paper: the pin. Lit from the top
/// left like the rest of the room, so its domed head catches the light
/// and casts a small shadow down and to the right.
class Pin extends StatelessWidget {
  const Pin({super.key, this.size = 16, this.semanticLabel = 'Pinned'});

  /// The head's diameter. The shadow reaches a little past it.
  final double size;

  /// Null where the pin is only an icon (the Pin menu row), so it never
  /// claims an item is pinned when it isn't.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    final pin = CustomPaint(
      size: Size.square(size * 1.3),
      painter: _PinPainter(brass: p.brass, shadow: p.shadow, head: size),
    );
    return semanticLabel == null
        ? ExcludeSemantics(child: pin)
        : Semantics(label: semanticLabel, child: pin);
  }
}

class _PinPainter extends CustomPainter {
  _PinPainter({required this.brass, required this.shadow, required this.head});

  final Color brass;
  final Color shadow;
  final double head;

  @override
  void paint(Canvas canvas, Size size) {
    final r = head / 2;
    final c = Offset(r, r);
    final lit = Color.lerp(brass, const Color(0xFFFFF6DE), 0.5)!;
    final deep = Color.lerp(brass, const Color(0xFF1E140A), 0.45)!;

    // Its shadow on the paper, where the needle goes in.
    canvas.drawCircle(
      c + Offset(r * 0.3, r * 0.45),
      r * 0.92,
      Paint()
        ..color = shadow.withValues(alpha: math.min(1, shadow.a * 2.2))
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.3),
    );
    // The domed head.
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.4, -0.45),
          radius: 1.05,
          colors: [lit, brass, deep],
          stops: const [0, 0.5, 1],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    // The pressed ring where the dome meets the rim.
    canvas.drawCircle(
      c,
      r * 0.64,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.11
        ..color = deep.withValues(alpha: 0.35),
    );
    // Its edge, and a glint on the dome.
    canvas.drawCircle(
      c,
      r - 0.4,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = deep.withValues(alpha: 0.8),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: c + Offset(-r * 0.32, -r * 0.38),
        width: r * 0.5,
        height: r * 0.3,
      ),
      Paint()
        ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.5)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.08),
    );
  }

  @override
  bool shouldRepaint(_PinPainter old) =>
      old.brass != brass || old.shadow != shadow || old.head != head;
}

/// Binding thread: Quire's only divider. Stitches vary slightly in length
/// and lift, like hand sewing; [seed] keeps each thread's pattern stable.
class StitchedThread extends StatelessWidget {
  const StitchedThread({super.key, this.seed = 0, this.color});

  final int seed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: const Size(double.infinity, 4),
        painter: _ThreadPainter(color ?? QuirePalette.of(context).thread, seed),
      ),
    );
  }
}

class _ThreadPainter extends CustomPainter {
  _ThreadPainter(this.color, this.seed);

  final Color color;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(seed);
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;
    final y = size.height / 2;
    var x = 0.0;
    while (x < size.width) {
      final len = 7 + rnd.nextDouble() * 3;
      final lift = (rnd.nextDouble() - 0.5) * 0.9;
      final end = math.min(x + len, size.width);
      canvas.drawLine(Offset(x, y + lift), Offset(end, y - lift), paint);
      x = end + 4 + rnd.nextDouble() * 1.5;
    }
  }

  @override
  bool shouldRepaint(_ThreadPainter old) =>
      old.color != color || old.seed != seed;
}

/// A tag, drawn as an index tab. Each tag owns a cut position (0–4), so the
/// same tag starts in the same column across the desk.
class TagTabData {
  const TagTabData(this.name, this.color, this.cut);

  final String name;
  final TabColor color;
  final int cut;
}

/// Tabs along the top edge of a sheet. Sized to their names (never cut);
/// a tab that would collide steps right.
class TagTabs extends StatelessWidget {
  const TagTabs({super.key, required this.tags});

  static const _cuts = 5;
  static const _gap = 3.0;

  static double heightOf(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(12) + 8;

  final List<TagTabData> tags;

  @override
  Widget build(BuildContext context) {
    final ordered = [...tags]..sort((a, b) => a.cut.compareTo(b.cut));
    return SizedBox(
      height: heightOf(context),
      child: CustomMultiChildLayout(
        delegate: _CutLayout(ordered.map((t) => t.cut).toList()),
        children: [
          for (var i = 0; i < ordered.length; i++)
            LayoutId(id: i, child: TagTab(ordered[i])),
        ],
      ),
    );
  }
}

class _CutLayout extends MultiChildLayoutDelegate {
  _CutLayout(this.cuts);

  final List<int> cuts;

  @override
  void performLayout(Size size) {
    final slot = (size.width - 24) / TagTabs._cuts;
    var right = double.negativeInfinity;
    for (var i = 0; i < cuts.length; i++) {
      final child = layoutChild(
        i,
        BoxConstraints(
          maxWidth: size.width,
          minHeight: size.height,
          maxHeight: size.height,
        ),
      );
      final x = math.max(12 + cuts[i] * slot, right + TagTabs._gap);
      // A tab that would run past the sheet's edge is set aside whole;
      // names are never cut, and every tag is still spoken by the sheet.
      if (x + child.width > size.width) {
        positionChild(i, const Offset(-100000, 0));
        continue;
      }
      positionChild(i, Offset(x, 0));
      right = x + child.width;
    }
  }

  @override
  bool shouldRelayout(_CutLayout old) => old.cuts.join() != cuts.join();
}

class TagTab extends StatelessWidget {
  const TagTab(this.tag, {super.key, this.vertical = false});

  final TagTabData tag;

  /// Reads top to bottom, for a tab rising out of a spine.
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    final label = Text(
      tag.name,
      maxLines: 1,
      softWrap: false,
      style: QuireTheme.caslon(
        12,
        weight: 600,
        height: 1,
      ).copyWith(color: tag.color.text(p)),
    );
    return Container(
      padding: vertical
          ? const EdgeInsets.fromLTRB(3, 6, 3, 4)
          : const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: tag.color.fill(p),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
      ),
      child: vertical
          ? RotatedBox(quarterTurns: 1, child: label)
          : Align(widthFactor: 1, child: label),
    );
  }
}
