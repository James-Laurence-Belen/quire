import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/quire_palette.dart';
import '../theme/quire_theme.dart';
import 'book_objects.dart';

/// A notebook: index cards bound on a binder ring, the cover in its card
/// stock. The stack beneath the cover is drawn from the real page count,
/// one edge per page; past [maxDrawn] pages the stack shows a break mark.
class RingedNotebook extends StatelessWidget {
  const RingedNotebook({
    super.key,
    required this.title,
    required this.stock,
    required this.pages,
    this.tags = const [],
    this.sealed = false,
    this.pinned = false,
    this.onTap,
  });

  static const width = 132.0;
  static const coverHeight = 156.0;
  static const pitch = 1.0;
  static const maxDrawn = 48;

  /// Space above the cover for the ring.
  static const ringClearance = 14.0;

  static double stackDepth(int pages) =>
      (pages.clamp(0, maxDrawn)) * pitch + (pages > maxDrawn ? 6 : 0);

  /// A sealed notebook hides its size: every one shows the same closed
  /// stack, so the page count never leaks through the drawing.
  static const sealedDepth = 10.0;

  final String title;
  final CardStock stock;
  final int pages;
  final List<TagTabData> tags;
  final bool sealed;
  final bool pinned;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    final theme = Theme.of(context);
    final countLabel = pages == 0
        ? 'empty'
        : '$pages ${pages == 1 ? 'page' : 'pages'}';
    final depth = sealed ? sealedDepth : stackDepth(pages);

    return Semantics(
      button: true,
      excludeSemantics: true,
      label: [
        title,
        'notebook',
        if (sealed) 'sealed' else countLabel,
        if (pinned) 'pinned',
        if (tags.isNotEmpty) 'tagged ${tags.map((t) => t.name).join(', ')}',
      ].join(', '),
      child: SizedBox(
        width: width,
        height: ringClearance + coverHeight + depth,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Page edges, one per page, under the cover.
            Positioned(
              left: 0,
              right: 0,
              top: ringClearance + coverHeight - 2,
              height: depth + 2,
              child: CustomPaint(
                painter: _EdgesPainter(
                  pages: pages,
                  sealed: sealed,
                  card: p.card,
                  edge: p.ruling,
                  shadow: p.shadow,
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: ringClearance,
              height: coverHeight,
              child: Material(
                color: stock.cover(p),
                borderRadius: BorderRadius.circular(4),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onTap,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 30, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _CoverTitle(
                          title,
                          style: theme.textTheme.titleMedium!.copyWith(
                            color: stock.inkOn(p),
                          ),
                        ),
                        const Spacer(),
                        if (sealed)
                          const WaxSeal(size: 30)
                        else
                          Text(
                            countLabel.toUpperCase(),
                            style: QuireTheme.typed(
                              stock.inkOn(p),
                            ).copyWith(fontWeight: FontWeight.w700),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Punched hole and the binder ring through it.
            Positioned(
              left: 8,
              top: 0,
              child: CustomPaint(
                size: const Size(30, 34),
                painter: _RingPainter(steel: p.steel, hole: p.ground),
              ),
            ),
            if (pinned)
              const Positioned(right: 12, top: 4, child: Paperclip(height: 30)),
            if (tags.isNotEmpty)
              Positioned(
                left: 44,
                right: 4,
                top: ringClearance - TagTabs.heightOf(context) + 1,
                child: TagTabs(tags: tags.take(2).toList(), compact: true),
              ),
          ],
        ),
      ),
    );
  }
}

/// Cover title that never breaks a word: if the longest word is wider than
/// the cover (large system text), the title shrinks just enough to fit it.
class _CoverTitle extends StatelessWidget {
  const _CoverTitle(this.text, {required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        var widest = 0.0;
        for (final word in text.split(' ')) {
          final tp = TextPainter(
            text: TextSpan(text: word, style: style),
            textDirection: TextDirection.ltr,
            textScaler: scaler,
          )..layout();
          if (tp.width > widest) widest = tp.width;
        }
        if (widest <= box.maxWidth) {
          return Text(
            text,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: style,
          );
        }
        // Android scales text non-linearly, so apply the user's scale here
        // and shrink the result, rather than shrinking before scaling.
        final scaled = scaler.scale(style.fontSize!);
        return Text(
          text,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          textScaler: TextScaler.noScaling,
          style: style.copyWith(
            fontSize: scaled * box.maxWidth / widest * 0.98,
          ),
        );
      },
    );
  }
}

class _EdgesPainter extends CustomPainter {
  _EdgesPainter({
    required this.pages,
    required this.sealed,
    required this.card,
    required this.edge,
    required this.shadow,
  });

  final int pages;
  final bool sealed;
  final Color card;
  final Color edge;
  final Color shadow;

  @override
  void paint(Canvas canvas, Size size) {
    if (pages == 0 && !sealed) return;
    final drawn = sealed ? 0 : pages.clamp(0, RingedNotebook.maxDrawn);
    final body = Paint()..color = card;
    final line = Paint()
      ..color = edge
      ..strokeWidth = 0.5;
    final depth = sealed
        ? RingedNotebook.sealedDepth
        : RingedNotebook.stackDepth(pages);
    canvas.drawRRect(
      RRect.fromLTRBAndCorners(
        1.5,
        0,
        size.width - 1.5,
        depth + 2,
        bottomLeft: const Radius.circular(3),
        bottomRight: const Radius.circular(3),
      ),
      body,
    );
    for (var i = 1; i <= drawn; i++) {
      final y = 2 + i * RingedNotebook.pitch - 0.4;
      canvas.drawLine(Offset(2.5, y), Offset(size.width - 2.5, y), line);
    }
    if (!sealed && pages > RingedNotebook.maxDrawn) {
      // Break mark: the stack continues past what is drawn.
      final y = depth - 2;
      final mark = Paint()
        ..color = edge
        ..strokeWidth = 1.4
        ..style = PaintingStyle.stroke;
      final cx = size.width / 2;
      canvas.drawLine(Offset(cx - 7, y + 3), Offset(cx - 2, y - 3), mark);
      canvas.drawLine(Offset(cx + 2, y + 3), Offset(cx + 7, y - 3), mark);
    }
    canvas.drawLine(
      Offset(3, depth + 2.5),
      Offset(size.width - 3, depth + 2.5),
      Paint()
        ..color = shadow
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_EdgesPainter old) =>
      old.pages != pages ||
      old.sealed != sealed ||
      old.card != card ||
      old.edge != edge;
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.steel, required this.hole});

  final Color steel;
  final Color hole;

  @override
  void paint(Canvas canvas, Size size) {
    const center = Offset(15, 15);
    const radius = 11.0;
    // Punched hole at the bottom of the ring; the ring dives into it.
    canvas.drawCircle(
      center + const Offset(0, radius),
      4.6,
      Paint()..color = hole,
    );
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.4
      ..strokeCap = StrokeCap.butt
      ..color = steel;
    const gap = 0.7;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi / 2 + gap / 2,
      2 * math.pi - gap,
      false,
      ring,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.steel != steel || old.hole != hole;
}
