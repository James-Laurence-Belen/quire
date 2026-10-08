import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/quire_palette.dart';
import '../theme/quire_theme.dart';

/// The wax seal with a pressed "Q". Marks every sealed item.
class WaxSeal extends StatelessWidget {
  const WaxSeal({super.key, this.size = 26});

  final double size;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    return Semantics(
      label: 'Sealed',
      child: CustomPaint(
        size: Size.square(size),
        painter: _WaxSealPainter(p.seal, p.sealInk),
      ),
    );
  }
}

class _WaxSealPainter extends CustomPainter {
  _WaxSealPainter(this.wax, this.letter);

  final Color wax;
  final Color letter;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 28;
    canvas.scale(s);
    // An uneven pour, never a perfect circle.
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
    canvas.drawPath(blob, Paint()..color = wax);
    canvas.drawCircle(
      const Offset(14, 14),
      8.4,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.black.withValues(alpha: 0.28),
    );
    final q = TextPainter(
      text: TextSpan(
        text: 'Q',
        style: TextStyle(
          fontFamily: QuireTheme.textFamily,
          fontSize: 12,
          fontVariations: const [FontVariation('wght', 640)],
          color: letter,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    q.paint(canvas, Offset(14 - q.width / 2, 14 - q.height / 2));
  }

  @override
  bool shouldRepaint(_WaxSealPainter old) =>
      old.wax != wax || old.letter != letter;
}

/// Steel paperclip: the pin.
class Paperclip extends StatelessWidget {
  const Paperclip({super.key, this.height = 30});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Pinned',
      child: CustomPaint(
        size: Size(height * 14 / 31, height),
        painter: _PaperclipPainter(QuirePalette.of(context).steel),
      ),
    );
  }
}

class _PaperclipPainter extends CustomPainter {
  _PaperclipPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.height / 31);
    final path = Path()
      ..moveTo(10, 9)
      ..lineTo(10, 22)
      ..arcToPoint(const Offset(4, 22), radius: const Radius.circular(3))
      ..lineTo(4, 6)
      ..arcToPoint(const Offset(13, 6), radius: const Radius.circular(4.5))
      ..lineTo(13, 23)
      ..arcToPoint(const Offset(1, 23), radius: const Radius.circular(6))
      ..lineTo(1, 10);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.7
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_PaperclipPainter old) => old.color != color;
}

/// A rubber date stamp in violet ink.
class DateStamp extends StatelessWidget {
  const DateStamp(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    return Transform.rotate(
      angle: -2.2 * math.pi / 180,
      child: Container(
        padding: const EdgeInsets.fromLTRB(6, 2, 6, 3),
        decoration: BoxDecoration(
          border: Border.all(color: p.stamp, width: 1.4),
          borderRadius: BorderRadius.circular(3),
        ),
        child: Text(
          text.toUpperCase(),
          style: QuireTheme.typed(
            p.stamp,
            size: 11.5,
          ).copyWith(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

/// A tag, drawn as the tab of a guide card. Each tag owns a fixed cut
/// position (0–4), so the same tag lines up down a whole stack of cards.
class TagTabData {
  const TagTabData(this.name, this.color, this.cut);

  final String name;
  final GuideColor color;
  final int cut;
}

class TagTabs extends StatelessWidget {
  const TagTabs({super.key, required this.tags, this.compact = false});

  static const _cuts = 5;
  static const _gap = 3.0;

  /// Tab height follows the phone's text size, so names never clip.
  static double heightOf(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(11) + 8;

  final List<TagTabData> tags;

  /// Too narrow for cut positions (a notebook cover): tabs sit side by side.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final height = heightOf(context);
    if (compact) {
      // Whole tabs that don't fit drop out of sight; a name is never cut.
      // The notebook's semantics label still lists every tag.
      return SizedBox(
        height: height,
        child: ClipRect(
          child: Wrap(
            spacing: _gap,
            children: [
              for (final tag in tags)
                SizedBox(height: height, child: _Tab(tag)),
            ],
          ),
        ),
      );
    }
    final ordered = [...tags]..sort((a, b) => a.cut.compareTo(b.cut));
    return SizedBox(
      height: height,
      child: CustomMultiChildLayout(
        delegate: _CutLayout(ordered.map((t) => t.cut).toList()),
        children: [
          for (var i = 0; i < ordered.length; i++)
            LayoutId(id: i, child: _Tab(ordered[i])),
        ],
      ),
    );
  }
}

/// Each tab starts at its tag's cut position; a tab that would collide with
/// the one before it steps right instead. Tabs are sized to their names.
class _CutLayout extends MultiChildLayoutDelegate {
  _CutLayout(this.cuts);

  final List<int> cuts;

  @override
  void performLayout(Size size) {
    final slot = (size.width - 24) / TagTabs._cuts;
    var right = 0.0;
    for (var i = 0; i < cuts.length; i++) {
      final child = layoutChild(
        i,
        BoxConstraints(
          maxWidth: size.width,
          minHeight: size.height,
          maxHeight: size.height,
        ),
      );
      final start = 12 + cuts[i] * slot;
      final x = i == 0
          ? start
          : (start > right + TagTabs._gap ? start : right + TagTabs._gap);
      positionChild(i, Offset(x, 0));
      right = x + child.width;
    }
  }

  @override
  bool shouldRelayout(_CutLayout old) => old.cuts.join() != cuts.join();
}

class _Tab extends StatelessWidget {
  const _Tab(this.tag);

  final TagTabData tag;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: tag.color.fill(p),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(5)),
      ),
      // Width hugs the name; height fills the tab row.
      child: Align(
        widthFactor: 1,
        child: Text(
          tag.name,
          maxLines: 1,
          softWrap: false,
          style: QuireTheme.typed(
            tag.color.text(p),
            size: 11,
          ).copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.2),
        ),
      ),
    );
  }
}
