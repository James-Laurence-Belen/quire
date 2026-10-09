import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/quire_palette.dart';
import '../theme/quire_theme.dart';
import 'book_objects.dart';
import 'room.dart';

/// An ink-filled primary button: paper text, nearly square corners.
class InkButton extends StatelessWidget {
  const InkButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: p.ink,
        foregroundColor: p.paper,
        disabledBackgroundColor: p.ink.withValues(alpha: 0.35),
        disabledForegroundColor: p.paper,
        minimumSize: const Size(0, 52),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
        textStyle: QuireTheme.caslon(18, weight: 600),
      ),
      child: Text(label),
    );
  }
}

/// A plain outlined choice in ink, for a sheet with more than one real
/// answer (Return pages to Shelf / Delete pages too).
class InkOutlineButton extends StatelessWidget {
  const InkOutlineButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: p.ink,
        side: BorderSide(color: p.ink, width: 1.4),
        minimumSize: const Size(0, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
        textStyle: QuireTheme.caslon(18, weight: 600),
      ),
      child: Text(label),
    );
  }
}

/// A quiet text action in soft ink (Cancel, Show password).
class QuietButton extends StatelessWidget {
  const QuietButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: p.inkSoft,
        minimumSize: const Size(48, 48),
        textStyle: QuireTheme.caslon(16),
      ),
      child: Text(label),
    );
  }
}

/// An underlined field with an italic soft-ink label.
class InkField extends StatelessWidget {
  const InkField({
    super.key,
    required this.controller,
    required this.label,
    this.obscure = false,
    this.autofocus = false,
    this.maxLength,
    this.onSubmitted,
    this.last = true,
  });

  final TextEditingController controller;
  final String label;
  final bool obscure;
  final bool autofocus;
  final int? maxLength;
  final ValueChanged<String>? onSubmitted;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    return TextField(
      controller: controller,
      obscureText: obscure,
      autofocus: autofocus,
      autocorrect: !obscure,
      enableSuggestions: !obscure,
      maxLength: maxLength,
      maxLengthEnforcement: MaxLengthEnforcement.enforced,
      textInputAction: last ? TextInputAction.done : TextInputAction.next,
      onSubmitted: onSubmitted,
      style: QuireTheme.caslon(18).copyWith(color: p.ink),
      cursorColor: p.ink,
      decoration: InputDecoration(
        labelText: label,
        counterText: '',
        labelStyle: QuireTheme.caslon(
          16,
          italic: true,
        ).copyWith(color: p.inkSoft),
        floatingLabelStyle: QuireTheme.caslon(
          15,
          italic: true,
        ).copyWith(color: p.inkSoft),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: p.inkSoft),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: p.ink, width: 1.6),
        ),
      ),
    );
  }
}

/// A line of quiet copy; italic ink for warnings and errors (never red).
class SheetNote extends StatelessWidget {
  const SheetNote(this.text, {super.key, this.strong = false, this.center});

  final String text;

  /// Italic ink: a warning or an error.
  final bool strong;
  final bool? center;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    return Text(
      text,
      textAlign: center == true ? TextAlign.center : TextAlign.start,
      style: QuireTheme.caslon(
        16,
        italic: strong,
        height: 1.45,
      ).copyWith(color: strong ? p.ink : p.inkSoft),
    );
  }
}

/// A sheet's heading.
class SheetTitle extends StatelessWidget {
  const SheetTitle(this.text, {super.key, this.center = false});

  final String text;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    return Semantics(
      header: true,
      child: Text(
        text,
        textAlign: center ? TextAlign.center : TextAlign.start,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: QuireTheme.caslon(
          22,
          weight: 600,
          height: 1.25,
        ).copyWith(color: p.ink),
      ),
    );
  }
}

/// Paper rising from the bottom: 3px corners and a stitched thread where
/// a drag handle would be. Swipe down or tap the dimmed room to close.
Future<T?> showPaperSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool padded = true,
}) {
  final p = QuirePalette.of(context);
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
        ? AnimationStyle.noAnimation
        : AnimationStyle(duration: const Duration(milliseconds: 250)),
    backgroundColor: p.paperRaised,
    barrierColor: p.shadow.withValues(alpha: 0.45),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(3)),
    ),
    builder: (sheet) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheet).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 14, 20, 10),
                child: StitchedThread(seed: 31),
              ),
              Padding(
                padding: padded
                    ? const EdgeInsets.fromLTRB(24, 8, 24, 16)
                    : const EdgeInsets.only(bottom: 12),
                child: builder(sheet),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// One row of an action list in a sheet: an ink icon (or a drawn object)
/// and a label, a full 56dp target.
class SheetAction extends StatelessWidget {
  const SheetAction({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.leading,
  });

  final String label;
  final IconData? icon;
  final Widget? leading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    return ListTile(
      minTileHeight: 56,
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
      leading: SizedBox(
        width: 28,
        child: Center(child: leading ?? Icon(icon, color: p.ink)),
      ),
      title: Text(label, style: Theme.of(context).textTheme.titleMedium),
      onTap: onTap,
    );
  }
}

/// Shakes its child gently twice whenever [trigger] changes (a wrong
/// password). Still when animations are removed.
class Shake extends StatefulWidget {
  const Shake({super.key, required this.trigger, required this.child});

  final int trigger;
  final Widget child;

  @override
  State<Shake> createState() => _ShakeState();
}

class _ShakeState extends State<Shake> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );

  @override
  void didUpdateWidget(Shake old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger &&
        !MediaQuery.disableAnimationsOf(context)) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (context, child) => Transform.translate(
      offset: Offset(math.sin(_c.value * math.pi * 4) * 6 * (1 - _c.value), 0),
      child: child,
    ),
    child: widget.child,
  );
}

/// The Undo slip (docs/design/15 §7): "Moved to the basket · Undo".
ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showUndo(
  BuildContext context,
  VoidCallback onUndo,
) {
  final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
  return messenger.showSnackBar(
    SnackBar(
      content: const Text('Moved to the basket'),
      duration: const Duration(seconds: 5),
      persist: false,
      action: SnackBarAction(
        label: 'Undo',
        textColor: QuirePalette.of(context).paper,
        onPressed: onUndo,
      ),
    ),
  );
}

/// A short plain message.
void say(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// A plain screen in the room: transparent bar, its title, a stitched
/// thread beneath.
class PaperScaffold extends StatelessWidget {
  const PaperScaffold({
    super.key,
    required this.body,
    this.title,
    this.titleWidget,
    this.actions,
  });

  final String? title;
  final Widget? titleWidget;
  final List<Widget>? actions;
  final Widget body;

  @override
  Widget build(BuildContext context) => Room(
    child: Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        flexibleSpace: const Room(),
        title: titleWidget ?? (title == null ? null : Text(title!)),
        actions: actions,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(6),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: StitchedThread(seed: 5),
          ),
        ),
      ),
      body: body,
    ),
  );
}

/// A section label with the binding thread running out from it.
class SectionHeading extends StatelessWidget {
  const SectionHeading(this.text, {super.key, this.seed = 9});

  final String text;
  final int seed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
    child: Semantics(
      header: true,
      child: Row(
        children: [
          Text(text, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(width: 12),
          Expanded(child: StitchedThread(seed: seed)),
        ],
      ),
    ),
  );
}

/// One item in a list (Index, Basket, All loose pages): an optional
/// leading mark, a title, a quiet second line, and trailing content.
class ItemRow extends StatelessWidget {
  const ItemRow({
    super.key,
    required this.title,
    this.titleSpan,
    this.detail,
    this.leading,
    this.trailing,
    this.sealed = false,
    this.semanticLabel,
    this.onTap,
    this.onLongPress,
  });

  final String title;

  /// The title with marks (search highlights); [title] is still spoken.
  final InlineSpan? titleSpan;
  final String? detail;
  final Widget? leading;
  final Widget? trailing;
  final bool sealed;
  final String? semanticLabel;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    final theme = Theme.of(context);
    // The row reads as one item; its trailing controls (Restore, a menu)
    // stay separate so TalkBack can reach each of them.
    final row = MergeSemantics(
      child: Semantics(
        label: semanticLabel,
        button: onTap != null,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                10,
                trailing == null ? 12 : 4,
                10,
              ),
              child: Row(
                children: [
                  if (leading != null) ...[
                    SizedBox(width: 28, child: Center(child: leading)),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (titleSpan != null)
                          Text.rich(
                            titleSpan!,
                            style: theme.textTheme.titleMedium,
                            semanticsLabel: title,
                          )
                        else
                          Text(title, style: theme.textTheme.titleMedium),
                        if (detail != null)
                          Text(
                            detail!,
                            style: theme.textTheme.labelSmall!.copyWith(
                              color: p.inkSoft,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (sealed) ...[
                    const SizedBox(width: 8),
                    const WaxSeal(size: 24),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (trailing == null) return row;
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Row(
        children: [
          Expanded(child: row),
          trailing!,
        ],
      ),
    );
  }
}

/// A stitched thread on its own line, as a divider.
class StitchedRule extends StatelessWidget {
  const StitchedRule({super.key, this.seed = 13});

  final int seed;

  @override
  Widget build(BuildContext context) =>
      SizedBox(height: 6, child: StitchedThread(seed: seed));
}
