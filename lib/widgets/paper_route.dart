import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/quire_palette.dart';

/// Where [context]'s widget sits on the screen, for a [PaperRoute] to open
/// from. Null if it isn't laid out.
Rect? rectOf(BuildContext context) {
  final box = context.findRenderObject();
  if (box is! RenderBox || !box.hasSize || !box.attached) return null;
  return box.localToGlobal(Offset.zero) & box.size;
}

/// A screen that opens out of the thing that was tapped: a desk sheet grows
/// into its page, a spine opens into its notebook, a fresh sheet rises from
/// the ribbon. The screen behind stays still, like the room around a book
/// being picked up.
///
/// A back swipe keeps Android's predictive back. Any other return folds the
/// screen back into its place. With "Remove animations" (or no [from]) it
/// is the theme's plain transition.
class PaperRoute<T> extends MaterialPageRoute<T> {
  PaperRoute({required super.builder, this.from, this.fill});

  /// The tapped object, in screen coordinates.
  final Rect? from;

  /// The object's own colour (paper, or a notebook's cloth), so the screen
  /// starts as the object and ends where it was.
  final Color? fill;

  /// Set while a back swipe drives this route, so predictive back plays
  /// unmixed until the swipe is cancelled or the route is gone.
  bool _bySwipe = false;

  @override
  Duration get transitionDuration => from == null
      ? super.transitionDuration
      : const Duration(milliseconds: 320);

  @override
  Duration get reverseTransitionDuration => from == null
      ? super.reverseTransitionDuration
      : const Duration(milliseconds: 240);

  // The screen underneath doesn't slide away; this one grows over it.
  @override
  bool canTransitionFrom(TransitionRoute<dynamic> previousRoute) =>
      from == null && super.canTransitionFrom(previousRoute);

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final origin = from;
    if (origin == null || MediaQuery.disableAnimationsOf(context)) {
      return super.buildTransitions(
        context,
        animation,
        secondaryAnimation,
        child,
      );
    }
    if (popGestureInProgress) {
      _bySwipe = true;
    } else if (animation.status == AnimationStatus.completed) {
      _bySwipe = false;
    }
    // One tree in both cases (so the screen keeps its state); only the
    // animations handed to each layer change.
    return _OpenFrom(
      animation: _bySwipe ? kAlwaysCompleteAnimation : animation,
      from: origin,
      fill: fill ?? QuirePalette.of(context).paperRaised,
      shadow: QuirePalette.of(context).shadow,
      child: super.buildTransitions(
        context,
        _bySwipe ? animation : kAlwaysCompleteAnimation,
        secondaryAnimation,
        child,
      ),
    );
  }
}

class _OpenFrom extends AnimatedWidget {
  const _OpenFrom({
    required Animation<double> animation,
    required this.from,
    required this.fill,
    required this.shadow,
    required this.child,
  }) : super(listenable: animation);

  final Rect from;
  final Color fill;
  final Color shadow;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final animation = listenable as Animation<double>;
    final v = animation.value;
    // Arrives decelerating; on the way back it slows into its place.
    final t = animation.status == AnimationStatus.reverse
        ? Curves.easeInCubic.transform(v)
        : Curves.easeOutCubic.transform(v);
    final open = v >= 1;
    return LayoutBuilder(
      builder: (context, box) {
        final size = box.biggest;
        final rect = Rect.lerp(from, Offset.zero & size, t)!;
        final radius = Radius.circular(3 * (1 - t));
        // The screen covers the opening object (cropped, never letterboxed),
        // its top edge on the object's top edge.
        final scale = math.max(
          rect.width / size.width,
          rect.height / size.height,
        );
        final dx = rect.center.dx - size.width * scale / 2;
        // The screen shows through once the object has started to open,
        // and is gone again before it folds back into place.
        final shown = Curves.easeOut.transform(
          ((v - 0.12) / 0.43).clamp(0.0, 1.0),
        );
        // Lifted highest mid-way, resting at both ends.
        final lift = math.sin(math.pi * t);
        return Stack(
          children: [
            Positioned.fromRect(
              rect: open ? Rect.zero : rect,
              child: open
                  ? const SizedBox.shrink()
                  : DecoratedBox(
                      decoration: BoxDecoration(
                        color: fill,
                        borderRadius: BorderRadius.all(radius),
                        boxShadow: [
                          BoxShadow(
                            color: shadow.withValues(alpha: shadow.a * lift),
                            offset: Offset(0, 4 + 6 * lift),
                            blurRadius: 10 + 14 * lift,
                          ),
                        ],
                      ),
                    ),
            ),
            Positioned.fill(
              child: ClipRRect(
                clipper: _RectClip(rect, radius),
                clipBehavior: open ? Clip.none : Clip.hardEdge,
                child: Transform(
                  transform: Matrix4.identity()
                    ..translateByDouble(dx, rect.top, 0, 1)
                    ..scaleByDouble(scale, scale, 1, 1),
                  child: Opacity(opacity: open ? 1 : shown, child: child),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _RectClip extends CustomClipper<RRect> {
  _RectClip(this.rect, this.radius);

  final Rect rect;
  final Radius radius;

  @override
  RRect getClip(Size size) => RRect.fromRectAndRadius(rect, radius);

  @override
  bool shouldReclip(_RectClip old) => old.rect != rect || old.radius != radius;
}
