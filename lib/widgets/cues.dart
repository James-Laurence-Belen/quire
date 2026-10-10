import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'paper_ui.dart';

// Short-lived motion cues that cross screens: an action on one screen (or
// in a sheet) plays out on the objects of another.

/// A set of item ids that changes as cues start and end.
class IdSet extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void add(Iterable<String> ids) => state = {...state, ...ids};

  void remove(Iterable<String> ids) =>
      state = {...state}..removeAll(ids.toSet());
}

/// Items on their way to the Basket: they lift and fade before they go.
final leavingProvider = NotifierProvider<IdSet, Set<String>>(IdSet.new);

/// Notebooks just bound: their spines are sewn on the shelf.
final sewingProvider = NotifierProvider<IdSet, Set<String>>(IdSet.new);

/// How long an item takes to lift away.
const leaveTime = Duration(milliseconds: 200);

/// How long a new notebook takes to be sewn (the stitches, then the thread
/// settling into the cloth).
const sewTime = Duration(milliseconds: 680);

/// Plays [ids] lifting away, then returns (at once with "Remove
/// animations").
Future<void> farewell(
  BuildContext context,
  WidgetRef ref,
  List<String> ids,
) async {
  if (MediaQuery.disableAnimationsOf(context)) return;
  await untilSheetsClear();
  final leaving = ref.read(leavingProvider.notifier)..add(ids);
  await Future<void>.delayed(leaveTime * timeDilation);
  leaving.remove(ids);
}

/// Marks [id] as just bound, for as long as its sewing plays.
void sew(WidgetRef ref, String id) {
  final sewing = ref.read(sewingProvider.notifier)..add([id]);
  Future<void>.delayed(sewTime * timeDilation, () => sewing.remove([id]));
}

/// An item that lifts a little and fades while it leaves for the Basket.
class Leaving extends ConsumerWidget {
  const Leaving({super.key, required this.id, required this.child});

  final String id;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final going = ref.watch(leavingProvider.select((s) => s.contains(id)));
    return TweenAnimationBuilder<double>(
      tween: Tween(end: going ? 1 : 0),
      duration: going ? leaveTime : Duration.zero,
      curve: Curves.easeInCubic,
      builder: (context, t, child) => Opacity(
        opacity: 1 - t,
        child: Transform.translate(offset: Offset(0, -10 * t), child: child),
      ),
      child: child,
    );
  }
}
