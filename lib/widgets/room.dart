import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/quire_palette.dart';

/// The room behind every screen. By day a sunlit room: light from above,
/// two shafts of window light falling from the upper left, the edges
/// settling into warm shade, and the paper's own grain. By Lamplight a
/// walnut room lit from above with softly darker edges. Anchored to the
/// screen top, so an app bar's slice of it (`Room()` with no child)
/// matches the page's.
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
          decoration: BoxDecoration(color: p.paper),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -1.2),
                radius: 1.2,
                colors: [p.glow, p.glow.withValues(alpha: 0)],
              ),
            ),
            child: CustomPaint(
              painter: _WindowLight(p.sunlight),
              foregroundPainter: _Grain(p.grain),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    // By day the shade gathers away from the window, and only
                    // at the far edges, never under text.
                    center: p.night
                        ? Alignment.center
                        : const Alignment(-0.2, -0.35),
                    // Measured against the width, so a tall phone needs the
                    // wider day radius to keep the lower text out of shade.
                    radius: p.night ? 1.05 : 1.5,
                    colors: [p.vignette.withValues(alpha: 0), p.vignette],
                    stops: p.night ? const [0.62, 1] : const [0.74, 1],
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

/// Sun through a window out of frame to the upper left: two soft-edged
/// shafts crossing the room, brightest where they enter and fading as
/// they fall.
class _WindowLight extends CustomPainter {
  _WindowLight(this.light);

  final Color light;

  @override
  void paint(Canvas canvas, Size size) {
    if (light.a == 0) return;
    final w = size.width;
    final h = size.height;
    // Each shaft: where it enters along the top edge, and its width.
    for (final (start, width, strength) in const [
      (-0.34, 0.30, 1.0),
      (0.02, 0.12, 0.85),
    ]) {
      final x0 = w * start;
      final x1 = x0 + w * width;
      // The fall: steep, as afternoon light comes in.
      final drop = h * 0.95;
      final run = w * 0.62;
      final shaft = Path()
        ..moveTo(x0, -h * 0.05)
        ..lineTo(x1, -h * 0.05)
        ..lineTo(x1 + run, drop)
        ..lineTo(x0 + run * 0.94, drop)
        ..close();
      final fade = ui.Gradient.linear(
        Offset(x0, 0),
        Offset(x0 + run, drop),
        [
          light.withValues(alpha: light.a * strength),
          light.withValues(alpha: 0),
        ],
      );
      canvas.drawPath(
        shaft,
        Paint()
          ..shader = fade
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
      );
    }
  }

  @override
  bool shouldRepaint(_WindowLight old) => old.light != light;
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
