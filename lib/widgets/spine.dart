import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/quire_palette.dart';
import '../theme/quire_theme.dart';
import 'book_objects.dart';
import 'cues.dart';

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
    this.lean = false,
    this.onTap,
    this.onLongPress,
    this.glow = false,
    this.lifted = false,
    this.sewing = false,
  });

  /// How far a book leans when it rests against its neighbour.
  static const leanAngle = 0.09;

  /// Extra room a leaning book needs beside its neighbour.
  static double leanRoom(BuildContext context, String title) =>
      heightOf(context, title) * math.sin(leanAngle) + 2;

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

  /// The book seen slightly from above and to the left: how much of its
  /// top shows, and how far its side recedes.
  static const topDepth = 9.0;
  static const sideDepth = 5.0;

  static double widthFor(int pages, {bool sealed = false}) => sealed
      ? sealedWidth
      : minWidth + (maxWidth - minWidth) * (pages.clamp(0, fullAt) / fullAt);

  /// Spines grow with the phone's text size so titles keep fitting.
  static double heightOf(BuildContext context, String title) {
    final scale = MediaQuery.textScalerOf(context).scale(15) / 15;
    // Notebooks come in a few formats, like a real shelf: pocket, octavo,
    // quarto, tall. Stable per title.
    const formats = [0.86, 0.94, 1.0, 1.08];
    final format = formats[title.codeUnits.fold(0, (a, c) => a + c) % 4];
    return baseHeight * scale.clamp(1.0, 1.6) * format;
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

  /// The last book on a part-filled shelf leans on the one beside it.
  final bool lean;
  final VoidCallback? onTap;

  /// Hold: the item menu.
  final VoidCallback? onLongPress;

  /// A page is held over it: its stitches glow brass ("add to this
  /// notebook").
  final bool glow;

  /// Raised off the board, about to open (and settling back after).
  final bool lifted;

  /// Just bound: thread sews down both joints, then sinks into the cloth.
  final bool sewing;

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

    final still = MediaQuery.disableAnimationsOf(context);

    return TweenAnimationBuilder<double>(
      tween: Tween(end: lifted && !still ? -8 : 0),
      duration: Duration(milliseconds: lifted ? 120 : 240),
      curve: Curves.easeOutCubic,
      builder: (context, y, child) =>
          Transform.translate(offset: Offset(0, y), child: child),
      child: RepaintBoundary(
        child: Semantics(
          button: true,
          excludeSemantics: true,
          label: [
            title,
            'notebook',
            if (sealed) 'sealed' else count,
            if (pinned) 'pinned',
            if (tag != null) 'tagged ${tag!.name}',
          ].join(', '),
          // Holding a spine opens its menu, headed by its full name.
          child: _Lean(
            lean: lean,
            room: lean ? leanRoom(context, title) : 0,
            child: SizedBox(
              width: width,
              height: (reserveTabRoom ? tabRise : 0) + height + topDepth,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // The cover's side, receding into the gap beside it.
                  Positioned(
                    left: width,
                    bottom: 0,
                    width: sideDepth,
                    height: height + topDepth,
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _SideFace(cloth: cloth.of(p), glow: p.glow),
                      ),
                    ),
                  ),
                  // The top: front board, page block, back board.
                  Positioned(
                    left: 0,
                    bottom: height,
                    width: width + sideDepth,
                    height: topDepth,
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _TopFace(
                          cloth: cloth.of(p),
                          pages: p.paperRaised,
                          rule: p.rule,
                          glow: p.glow,
                          spine: width,
                        ),
                      ),
                    ),
                  ),
                  // The tag rises out of the page block.
                  if (tag != null)
                    Positioned(
                      left: 6 + sideDepth * 0.5,
                      bottom: height + topDepth * 0.3,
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
                      thread: p.thread,
                      glow: p.glow,
                      shadow: p.shadow,
                      seed: title.hashCode,
                      onTap: onTap,
                      onLongPress: onLongPress,
                      child: Padding(
                        // Title panel between the raised bands.
                        padding: EdgeInsets.fromLTRB(
                          0,
                          height * _bandAt + 10,
                          0,
                          sealed
                              ? height * 0.07 + sealSize + 6
                              : height * _bandAt + 10,
                        ),
                        child: RotatedBox(
                          quarterTurns: 1,
                          child: _SpineLabel(
                            title: title,
                            count: !sealed && pages > 0 ? roman(pages) : null,
                            foil: foil,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (sewing && !still)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: height,
                      child: IgnorePointer(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: sewTime,
                          builder: (context, t, _) => CustomPaint(
                            painter: _Sewing(thread: p.thread, t: t),
                          ),
                        ),
                      ),
                    ),
                  // The seal is poured across the spine, overlapping both edges.
                  if (sealed)
                    Positioned(
                      left: (width - sealSize) / 2,
                      bottom: height * 0.07,
                      child: IgnorePointer(
                        child: WaxSeal(size: sealSize, semanticLabel: null),
                      ),
                    ),
                  if (glow)
                    Positioned(
                      left: -3,
                      right: -3,
                      bottom: -3,
                      height: height + 6,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(3),
                            border: Border.all(color: p.brass, width: 2.5),
                            boxShadow: [
                              BoxShadow(
                                color: p.brass.withValues(alpha: 0.45),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                        ),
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
        ),
      ),
    );
  }

  /// Where the raised bands sit, as a fraction of the height from each end.
  static const _bandAt = 0.13;
}

/// The gold title and Roman count down a spine. On one line it scales
/// down exactly to fit (never cut), but not below a readable 12. Past that
/// it takes two lines at 12, breaking only between words; a single word too
/// long even for that shrinks just enough to fit whole.
class _SpineLabel extends StatelessWidget {
  const _SpineLabel({
    required this.title,
    required this.count,
    required this.foil,
  });

  static const _full = 17.0;
  static const _floor = 12.0;

  final String title;
  final String? count;
  final Color foil;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    TextStyle titleStyle(double size, {double height = 1}) => QuireTheme.caslon(
      size,
      weight: 600,
      tracking: 0.6,
      height: height,
    ).copyWith(color: foil);
    final countStyle = QuireTheme.caslon(
      12,
      weight: 600,
      tracking: 0.4,
      height: 1,
    ).copyWith(color: foil);
    double widthOf(String text, TextStyle style) => (TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout()).width;

    final countText = count == null ? null : Text(count!, style: countStyle);

    return LayoutBuilder(
      builder: (context, box) {
        final countRoom = count == null
            ? 0.0
            : widthOf(count!, countStyle) + 10;
        final natural = widthOf(title, titleStyle(_full)) + countRoom;
        // One line, scaled exactly by FittedBox: never cut, never broken.
        if (natural * _floor / _full <= box.maxWidth) {
          return Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    softWrap: false,
                    style: titleStyle(_full),
                  ),
                  if (countText != null) ...[
                    const SizedBox(width: 10),
                    countText,
                  ],
                ],
              ),
            ),
          );
        }
        // Two lines at 12, broken between words only.
        final room = box.maxWidth - countRoom;
        final longest = title
            .split(' ')
            .map((w) => widthOf(w, titleStyle(_floor)))
            .fold(0.0, (a, b) => a > b ? a : b);
        final size = longest > room ? _floor * room / longest * 0.97 : _floor;
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: titleStyle(size, height: 1.1),
              ),
            ),
            if (countText != null) ...[const SizedBox(width: 10), countText],
          ],
        );
      },
    );
  }
}

/// Tilts a book so its top rests on its left-hand neighbour, its foot
/// sliding out on the board.
class _Lean extends StatelessWidget {
  const _Lean({required this.lean, required this.room, required this.child});

  final bool lean;
  final double room;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!lean) return child;
    return Padding(
      padding: EdgeInsets.only(left: room),
      child: Transform.rotate(
        angle: -Spine.leanAngle,
        alignment: Alignment.bottomRight,
        child: child,
      ),
    );
  }
}

class _Cloth extends StatelessWidget {
  const _Cloth({
    required this.cloth,
    required this.foil,
    required this.thread,
    required this.glow,
    required this.shadow,
    required this.seed,
    required this.child,
    this.onTap,
    this.onLongPress,
  });

  final Color cloth;
  final Color foil;
  final Color thread;
  final Color glow;
  final Color shadow;
  final int seed;
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    // The book stands proud of the case's back and casts onto it.
    return DecoratedBox(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(color: shadow, offset: const Offset(3, 1), blurRadius: 6),
        ],
      ),
      child: Material(
        color: cloth,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: CustomPaint(
            painter: _SpinePainter(
              foil: foil,
              thread: thread,
              glow: glow,
              seed: seed,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Cloth weave, the rounded spine's light, the raised bands in gold, and a
/// sewn headband in binding thread.
class _SpinePainter extends CustomPainter {
  _SpinePainter({
    required this.foil,
    required this.thread,
    required this.glow,
    required this.seed,
  });

  final Color foil;
  final Color thread;
  final Color glow;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(seed);
    final rect = Offset.zero & size;

    // Weave: threads at uneven strength, never a perfect mesh.
    final weave = Paint()..strokeWidth = 1;
    for (var y = 0.0; y < size.height; y += 2.6 + rnd.nextDouble() * 0.8) {
      weave.color = Colors.white.withValues(
        alpha: 0.015 + rnd.nextDouble() * 0.03,
      );
      canvas.drawLine(Offset(0, y), Offset(size.width, y), weave);
    }
    for (var x = 0.0; x < size.width; x += 2.6 + rnd.nextDouble() * 0.8) {
      weave.color = Colors.black.withValues(
        alpha: 0.025 + rnd.nextDouble() * 0.04,
      );
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), weave);
    }

    // A rounded spine: deep shade, a highlight off-centre, shade again.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.black.withValues(alpha: 0.38),
            Colors.white.withValues(alpha: 0.10),
            Colors.white.withValues(alpha: 0.03),
            Colors.black.withValues(alpha: 0.30),
          ],
          stops: const [0, 0.34, 0.58, 1],
        ).createShader(rect),
    );

    // Lamplight falls on the tops of the books.
    if (glow.a > 0) {
      canvas.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [glow, glow.withValues(alpha: 0)],
            stops: const [0, 0.45],
          ).createShader(rect),
      );
    }

    // Raised bands: a ridge across the spine, ruled in gold either side.
    for (final y in [
      size.height * Spine._bandAt,
      size.height * (1 - Spine._bandAt),
    ]) {
      // The ridge: lit on top, shaded below, with its own shadow beneath.
      canvas.drawRect(
        Rect.fromLTWH(0, y - 2.5, size.width, 5),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white.withValues(alpha: 0.22),
              Colors.black.withValues(alpha: 0.10),
              Colors.black.withValues(alpha: 0.32),
            ],
          ).createShader(Rect.fromLTWH(0, y - 2.5, size.width, 5)),
      );
      canvas.drawRect(
        Rect.fromLTWH(0, y + 2.5, size.width, 3),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withValues(alpha: 0.18),
              Colors.black.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromLTWH(0, y + 2.5, size.width, 3)),
      );
      final rule = Paint()
        ..color = foil
        ..strokeWidth = 0.9;
      for (final dy in [-5.0, 5.0]) {
        canvas.drawLine(
          Offset(4, y + dy),
          Offset(size.width - 4, y + dy),
          rule,
        );
      }
    }

    // The foot sits in the board's shadow.
    final foot = Rect.fromLTWH(
      0,
      size.height * 0.86,
      size.width,
      size.height * 0.14,
    );
    canvas.drawRect(
      foot,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withValues(alpha: 0),
            Colors.black.withValues(alpha: 0.28),
          ],
        ).createShader(foot),
    );

    // Foil fillets at head and tail.
    final fillet = Paint()
      ..color = foil.withValues(alpha: 0.7)
      ..strokeWidth = 0.8;
    for (final y in [9.0, size.height - 9]) {
      canvas.drawLine(Offset(4, y), Offset(size.width - 4, y), fillet);
    }

    // Headband: a sewn bead of thread along the head, by hand.
    final bead = Paint()
      ..color = thread
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    var x = 3.0;
    while (x + 2 <= size.width - 3) {
      final len = 2 + rnd.nextDouble() * 1.5;
      canvas.drawLine(
        Offset(x, 3 + (rnd.nextDouble() - 0.5) * 0.6),
        Offset(math.min(x + len, size.width - 3), 3),
        bead,
      );
      x += len + 1.6 + rnd.nextDouble();
    }
  }

  @override
  bool shouldRepaint(_SpinePainter old) =>
      old.foil != foil ||
      old.seed != seed ||
      old.glow != glow ||
      old.thread != thread;
}

/// The side of the front cover, receding up and to the right.
class _SideFace extends CustomPainter {
  _SideFace({required this.cloth, required this.glow});

  final Color cloth;
  final Color glow;

  @override
  void paint(Canvas canvas, Size size) {
    final d = Spine.topDepth;
    final face = Path()
      ..moveTo(0, d)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - d)
      ..lineTo(0, size.height)
      ..close();
    final rect = Offset.zero & size;
    canvas.drawPath(
      face,
      Paint()..color = Color.lerp(cloth, Colors.black, 0.45)!,
    );
    canvas.drawPath(
      face,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.alphaBlend(glow, Colors.white.withValues(alpha: 0.10)),
            Colors.black.withValues(alpha: 0.25),
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_SideFace old) => old.cloth != cloth || old.glow != glow;
}

/// The book's top in perspective: the front board's edge, the cream page
/// block with its leaves, and the back board.
class _TopFace extends CustomPainter {
  _TopFace({
    required this.cloth,
    required this.pages,
    required this.rule,
    required this.glow,
    required this.spine,
  });

  final Color cloth;
  final Color pages;
  final Color rule;
  final Color glow;
  final double spine;

  /// The strip of the top face between depths [a] and [b] (0 = front).
  Path _strip(Size size, double a, double b) {
    final s = size.width - spine;
    final h = size.height;
    return Path()
      ..moveTo(a * s, h * (1 - a))
      ..lineTo(spine + a * s, h * (1 - a))
      ..lineTo(spine + b * s, h * (1 - b))
      ..lineTo(b * s, h * (1 - b))
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      _strip(size, 0, 0.22),
      Paint()
        ..color = Color.alphaBlend(
          glow,
          Color.lerp(cloth, Colors.white, 0.16)!,
        ),
    );
    canvas.drawPath(
      _strip(size, 0.22, 0.84),
      Paint()..color = Color.alphaBlend(glow, pages),
    );
    final leaf = Paint()
      ..color = rule
      ..strokeWidth = 0.6;
    final s = size.width - spine;
    for (final t in [0.36, 0.5, 0.64, 0.76]) {
      final y = size.height * (1 - t);
      canvas.drawLine(Offset(t * s, y), Offset(spine + t * s, y), leaf);
    }
    canvas.drawPath(
      _strip(size, 0.84, 1),
      Paint()..color = Color.lerp(cloth, Colors.black, 0.2)!,
    );
  }

  @override
  bool shouldRepaint(_TopFace old) =>
      old.cloth != cloth ||
      old.pages != pages ||
      old.glow != glow ||
      old.spine != spine;
}

/// Binding: stitches run down both joints of the spine, top to bottom,
/// then the thread sinks into the cloth.
class _Sewing extends CustomPainter {
  _Sewing({required this.thread, required this.t});

  final Color thread;
  final double t;

  /// Share of the time spent stitching; the rest, settling in.
  static const _stitching = 0.65;

  @override
  void paint(Canvas canvas, Size size) {
    final sewn = Curves.easeInOut.transform((t / _stitching).clamp(0.0, 1.0));
    final fade = ((t - _stitching) / (1 - _stitching)).clamp(0.0, 1.0);
    final pen = Paint()
      ..color = thread.withValues(alpha: thread.a * (1 - fade))
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    const stitch = 5.0, gap = 4.0, inset = 5.0, ends = 7.0;
    final reach = ends + (size.height - 2 * ends) * sewn;
    for (final x in [inset, size.width - inset]) {
      for (var y = ends; y < reach; y += stitch + gap) {
        canvas.drawLine(
          Offset(x, y),
          Offset(x, math.min(y + stitch, reach)),
          pen,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Sewing old) => old.t != t || old.thread != thread;
}
