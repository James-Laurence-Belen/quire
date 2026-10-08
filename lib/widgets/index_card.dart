import 'package:flutter/material.dart';

import '../theme/quire_palette.dart';
import 'book_objects.dart';

/// A loose page, drawn as a ruled index card: title above the red head
/// rule, ruled lines below, the edit date stamped on the ruling.
class IndexCard extends StatelessWidget {
  const IndexCard({
    super.key,
    required this.title,
    required this.stamp,
    this.tags = const [],
    this.sealed = false,
    this.pinned = false,
    this.onTap,
  });

  final String title;
  final String stamp;
  final List<TagTabData> tags;
  final bool sealed;
  final bool pinned;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    final theme = Theme.of(context);
    final description = [
      title,
      'loose page',
      if (sealed) 'sealed',
      if (pinned) 'pinned',
      'edited $stamp',
      if (tags.isNotEmpty) 'tagged ${tags.map((t) => t.name).join(', ')}',
    ].join(', ');

    return Semantics(
      button: true,
      label: description,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TagTabs(tags: tags),
          Stack(
            clipBehavior: Clip.none,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: [
                    BoxShadow(
                      color: p.shadow,
                      offset: const Offset(0, 1),
                      blurRadius: 2,
                    ),
                    BoxShadow(
                      color: p.shadow.withValues(alpha: p.shadow.a * 0.5),
                      offset: const Offset(0, 4),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Material(
                  color: p.card,
                  borderRadius: BorderRadius.circular(4),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onTap,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 14, 16, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Text(
                                  title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleMedium,
                                ),
                              ),
                              if (sealed) ...[
                                const SizedBox(width: 12),
                                const WaxSeal(size: 26),
                              ],
                              // Keeps long titles clear of the clip.
                              if (pinned) const SizedBox(width: 24),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Container(height: 1.6, color: p.headRule),
                          _Ruled(color: p.ruling, stamp: stamp),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (pinned)
                const Positioned(
                  right: 18,
                  top: -9,
                  child: Paperclip(height: 28),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Ruled extends StatelessWidget {
  const _Ruled({required this.color, required this.stamp});

  final Color color;
  final String stamp;

  static const _pitch = 22.0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _pitch * 2 + 8,
      child: Stack(
        children: [
          for (var i = 1; i <= 2; i++)
            Positioned(
              left: -18,
              right: -16,
              top: _pitch * i,
              child: Container(height: 1, color: color),
            ),
          Positioned(right: 0, top: _pitch - 12, child: DateStamp(stamp)),
        ],
      ),
    );
  }
}
