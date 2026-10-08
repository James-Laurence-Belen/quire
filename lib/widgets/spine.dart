import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/quire_palette.dart';
import '../theme/quire_theme.dart';
import 'book_objects.dart';

/// A notebook standing on the shelf: a cloth-bound spine whose thickness is
/// its page count, title and Roman count stamped in gold down its length.
class Spine extends StatelessWidget {
  const Spine({
    super.key,
    required this.title,
    required this.cloth,
    required this.pages,
    this.tag,
    this.sealed = false,
    this.pinned = false,
    this.reserveTabRoom = true,
    this.onTap,
  });

  /// Base height at normal text size; books vary a little around it.
  static const baseHeight = 188.0;

  /// 48dp keeps the thinnest spine a full Android touch target.
  static const minWidth = 48.0;
  static const maxWidth = 72.0;

  /// Pages at which a spine reaches full thickness.
  static const fullAt = 60;

  /// Sealed notebooks all stand at one width, so size never leaks.
  static const sealedWidth = 56.0;

  /// Room above the spine for a tag tab to rise.
  static const tabRise = 46.0;

  static double widthFor(int pages, {bool sealed = false}) => sealed
      ? sealedWidth
      : minWidth + (maxWidth - minWidth) * (pages.clamp(0, fullAt) / fullAt);

  /// Spines grow with the phone's text size so titles keep fitting.
  static double heightOf(BuildContext context, String title) {
    final scale = MediaQuery.textScalerOf(context).scale(15) / 15;
    // A stable per-book variation of a few dp, like a real shelf.
    final vary = (title.hashCode % 9) - 4.0;
    return baseHeight * scale.clamp(1.0, 1.6) + vary * 2;
  }

  final String title;
  final Cloth cloth;
  final int pages;
  final TagTabData? tag;
  final bool sealed;
  final bool pinned;

  /// Whether to leave room above for a tag tab; a shelf row with no tags
  /// doesn't need it.
  final bool reserveTabRoom;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    final foil = Cloth.foilOf(p);
    final width = widthFor(pages, sealed: sealed);
    final height = heightOf(context, title);
    final count = pages == 0
        ? 'empty'
        : '$pages ${pages == 1 ? 'page' : 'pages'}';
    final sealSize = width + 10;

    return Semantics(
      button: true,
      excludeSemantics: true,
      label: [
        title,
        'notebook',
        if (sealed) 'sealed' else count,
        if (pinned) 'pinned',
        if (tag != null) 'tagged ${tag!.name}',
      ].join(', '),
      // Hold a spine to read its full name (docs/design/06 Â§2).
      child: Tooltip(
        message: title,
        triggerMode: TooltipTriggerMode.longPress,
        child: SizedBox(
          width: width,
          height: (reserveTabRoom ? tabRise : 0) + height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              if (tag != null)
                Positioned(
                  left: 6,
                  bottom: height - 2,
                  child: TagTab(tag!, vertical: true),
                ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: height,
                child: _Cloth(
                  cloth: cloth.of(p),
                  foil: foil,
                  seed: title.hashCode,
                  onTap: onTap,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      0,
                      18,
                      0,
                      sealed ? height * 0.18 + sealSize + 8 : 18,
                    ),
                    child: RotatedBox(
                      quarterTurns: 1,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              softWrap: false,
                              style: QuireTheme.caslon(
                                15,
                                weight: 600,
                                tracking: 0.5,
                                height: 1,
                              ).copyWith(color: foil),
                            ),
                          ),
                          if (!sealed && pages > 0) ...[
                            const SizedBox(width: 10),
                            Text(
                              roman(pages),
                              style: QuireTheme.caslon(
                                12,
                                weight: 600,
                                tracking: 0.4,
                                height: 1,
                              ).copyWith(color: foil),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // The seal is poured across the spine, overlapping both edges.
              if (sealed)
                Positioned(
                  left: (width - sealSize) / 2,
                  bottom: height * 0.18,
                  child: IgnorePointer(
                    child: WaxSeal(size: sealSize, semanticLabel: null),
                  ),
                ),
              if (pinned)
                Positioned(
                  right: -4,
                  bottom: height - 18,
                  child: const Paperclip(height: 28),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Cloth extends StatelessWidget {
  const _Cloth({
    required this.cloth,
    required this.foil,
    required this.seed,
    required this.child,
    this.onTap,
  });

  final Color cloth;
  final Color foil;
  final int seed;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: cloth,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: CustomPaint(
          painter: _SpinePainter(foil: foil, seed: seed),
          child: child,
        ),
      ),
    );
  }
}

/// Cloth weave, the rounded spine's light, the foil frame, and hand-sewn
/// head and tail stitches.
class _SpinePainter extends CustomPainter {
  _SpinePainter({required this.foil, required this.seed});

  final Color foil;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(seed);
    final rect = Offset.zero & size;

    // Weave: threads at uneven strength, never a perfect mesh.
    final weave = Paint()..strokeWidth = 1;
    for (var y = 0.0; y < size.height; y += 2.6 + rnd.nextDouble() * 0.8) {
      weave.color = Colors.white.withValues(
        alpha: 0.02 + rnd.nextDouble() * 0.035,
      );
      canvas.drawLine(Offset(0, y), Offset(size.width, y), weave);
    }
    for (var x = 0.0; x < size.width; x += 2.6 + rnd.nextDouble() * 0.8) {
      weave.color = Colors.black.withValues(
        alpha: 0.03 + rnd.nextDouble() * 0.05,
      );
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), weave);
    }

    // A rounded spine: shade, a soft highlight off-center, shade again.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.black.withValues(alpha: 0.30),
            Colors.white.withValues(alpha: 0.07),
            Colors.white.withValues(alpha: 0.02),
            Colors.black.withValues(alpha: 0.22),
          ],
          stops: const [0, 0.32, 0.6, 1],
        ).createShader(rect),
    );

    // Foil frame.
    canvas.drawRect(
      Rect.fromLTWH(5, 5, size.width - 10, size.height - 10),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = foil.withValues(alpha: 0.55),
    );

    // Head and tail stitches, sewn by hand.
    final stitch = Paint()
      ..color = foil.withValues(alpha: 0.6)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    for (final y in [12.0, size.height - 12]) {
      var x = 10.0;
      while (x + 3 <= size.width - 9) {
        final len = 3 + rnd.nextDouble() * 2;
        final lift = (rnd.nextDouble() - 0.5) * 0.8;
        canvas.drawLine(
          Offset(x, y + lift),
          Offset(math.min(x + len, size.width - 9), y - lift),
          stitch,
        );
        x += len + 2.5 + rnd.nextDouble() * 1.5;
      }
    }
  }

  @override
  bool shouldRepaint(_SpinePainter old) => old.foil != foil || old.seed != seed;
}
