import 'package:flutter/material.dart';

import '../theme/quire_palette.dart';

/// The room behind every screen: paper by day; by Lamplight a walnut room
/// lit from above with softly darker edges. Anchored to the screen top, so
/// an app bar's slice of it (`Room()` with no child) matches the page's.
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
