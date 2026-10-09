import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/quire_palette.dart';
import '../theme/quire_theme.dart';

/// The room behind every screen. By day the wall is printed like a book's
/// endpaper: a diamond lattice with a fleuron in every cell, pale on a warm
/// paper a step deeper than the sheets. By Lamplight a walnut room lit
/// from above with softly darker edges. Anchored to the screen top, so an
/// app bar's slice of it (`Room()` with no child) matches the page's.
class Room extends StatelessWidget {
  const Room({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    final screen = MediaQuery.sizeOf(context);
    final room = SizedBox(
      width: screen.width,
      height: screen.height,
      child: RepaintBoundary(
        child: DecoratedBox(
          // A gradient replaces a BoxDecoration's color, so paper goes first.
          decoration: BoxDecoration(color: p.wall),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -1.2),
                radius: 1.2,
                colors: [p.glow, p.glow.withValues(alpha: 0)],
              ),
            ),
            child: CustomPaint(
              painter: _Endpaper(p.wallPrint),
              foregroundPainter: _Grain(p.grain),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    radius: 1.05,
                    colors: [p.vignette.withValues(alpha: 0), p.vignette],
                    stops: const [0.62, 1],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (child == null) {
      return ClipRect(
        child: OverflowBox(
          alignment: Alignment.topCenter,
          maxHeight: screen.height,
          child: room,
        ),
      );
    }
    return Stack(children: [room, child!]);
  }
}

/// A book's endpaper: a diamond lattice of fine rules, a small dot where
/// they cross, and a fleuron in every cell, turned on alternate rows like
/// a printed repeat.
class _Endpaper extends CustomPainter {
  _Endpaper(this.print);

  final Color print;

  /// The cell: lattice rules every [_cell] px along each diagonal.
  static const _cell = 46.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (print.a == 0) return;
    final rule = Paint()
      ..color = print
      ..strokeWidth = 1.1;
    final reach = size.width + size.height;
    // Rules at +45° and -45°, both anchored to the screen's top left.
    for (var c = -size.height; c < reach; c += _cell) {
      canvas
        ..drawLine(Offset(c, 0), Offset(c + size.height, size.height), rule)
        ..drawLine(Offset(c, 0), Offset(c - size.height, size.height), rule);
    }
    final dot = Paint()..color = print;
    final glyph = TextPainter(
      text: TextSpan(
        text: '❦',
        style: QuireTheme.caslon(13).copyWith(color: print),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    // Crossings sit on a grid of half-cells; cell centres between them.
    final half = _cell / 2;
    var row = 0;
    for (var y = 0.0; y < size.height + _cell; y += half, row++) {
      final offset = row.isEven ? 0.0 : half;
      for (var x = offset; x < size.width + _cell; x += _cell) {
        canvas.drawCircle(Offset(x, y), 1.6, dot);
        // The cell centre half a step to the right.
        final cx = x + half;
        canvas
          ..save()
          ..translate(cx, y)
          ..rotate(row.isEven ? 0 : math.pi);
        glyph.paint(canvas, Offset(-glyph.width / 2, -glyph.height / 2));
        canvas.restore();
      }
    }
    glyph.dispose();
  }

  @override
  bool shouldRepaint(_Endpaper old) => old.print != print;
}

/// The paper's fibre: fine specks, fixed in place, too faint to read as
/// a pattern.
class _Grain extends CustomPainter {
  _Grain(this.color);

  final Color color;

  static Float32List? _points;
  static Size? _for;

  @override
  void paint(Canvas canvas, Size size) {
    if (color.a == 0) return;
    if (_for != size) {
      final rnd = math.Random(7);
      final n = (size.width * size.height / 70).round();
      final pts = Float32List(n * 2);
      for (var i = 0; i < n; i++) {
        pts[i * 2] = rnd.nextDouble() * size.width;
        pts[i * 2 + 1] = rnd.nextDouble() * size.height;
      }
      _points = pts;
      _for = size;
    }
    canvas.drawRawPoints(
      ui.PointMode.points,
      _points!,
      Paint()
        ..color = color
        ..strokeWidth = 1.1
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_Grain old) => old.color != color;
}
