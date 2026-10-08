import 'package:flutter/material.dart';

import '../theme/quire_palette.dart';
import '../theme/quire_theme.dart';
import '../widgets/book_objects.dart';
import '../widgets/room.dart';

/// The launch screen: the seal presses on, the name sits under it, then
/// the cover lifts away. Settings can turn it off.
class LaunchCover extends StatefulWidget {
  const LaunchCover({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<LaunchCover> createState() => _LaunchCoverState();
}

class _LaunchCoverState extends State<LaunchCover>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );

  @override
  void initState() {
    super.initState();
    _c.forward().whenComplete(widget.onDone);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    final still = MediaQuery.disableAnimationsOf(context);
    // 0–0.35 the seal presses on; hold; 0.8–1 the cover lifts away.
    final press = CurvedAnimation(
      parent: _c,
      curve: const Interval(0, 0.35, curve: Curves.easeOutCubic),
    );
    final lift = CurvedAnimation(
      parent: _c,
      curve: const Interval(0.8, 1, curve: Curves.easeInCubic),
    );
    return IgnorePointer(
      ignoring: _c.value > 0.8,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) =>
            Opacity(opacity: 1 - lift.value, child: child),
        child: Room(
          child: Material(
            type: MaterialType.transparency,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedBuilder(
                    animation: press,
                    builder: (context, child) => Transform.scale(
                      scale: still ? 1 : 1.25 - 0.25 * press.value,
                      child: Opacity(
                        opacity: still ? 1 : press.value,
                        child: child,
                      ),
                    ),
                    child: const WaxSeal(size: 84, semanticLabel: null),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Quire',
                    style: QuireTheme.caslon(
                      44,
                      weight: 600,
                      height: 1.1,
                    ).copyWith(color: p.ink),
                  ),
                  const SizedBox(height: 14),
                  const SizedBox(width: 160, child: StitchedThread(seed: 7)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
