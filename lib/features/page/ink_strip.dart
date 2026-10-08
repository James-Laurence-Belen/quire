import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';

import '../../theme/quire_palette.dart';
import '../../theme/quire_theme.dart';
import '../../widgets/book_objects.dart';

/// The quiet strip above the keyboard while writing: bold, italic,
/// underline, ink and checklist. It disappears when the page isn't being
/// written on.
class InkStrip extends StatefulWidget {
  const InkStrip({super.key, required this.controller});

  final QuillController controller;

  @override
  State<InkStrip> createState() => _InkStripState();
}

class _InkStripState extends State<InkStrip> {
  var _choosingInk = false;

  QuillController get _c => widget.controller;

  @override
  void initState() {
    super.initState();
    _c.addListener(_refresh);
  }

  @override
  void dispose() {
    _c.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() => setState(() {});

  bool _has(Attribute<dynamic> a) =>
      _c.getSelectionStyle().attributes[a.key]?.value == a.value;

  void _toggle(Attribute<dynamic> a) =>
      _c.formatSelection(_has(a) ? Attribute.clone(a, null) : a);

  bool get _isChecklist {
    final list = _c.getSelectionStyle().attributes[Attribute.list.key]?.value;
    return list == 'checked' || list == 'unchecked';
  }

  PenInk get _ink => PenInk.fromKey(
    _c.getSelectionStyle().attributes[Attribute.color.key]?.value as String?,
  );

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    return Material(
      color: p.paperRaised,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const StitchedThread(seed: 21),
            SizedBox(height: 52, child: _choosingInk ? _inks(p) : _tools(p)),
          ],
        ),
      ),
    );
  }

  Widget _tools(QuirePalette p) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _Tool(
          letter: _Letter('B', weight: 700),
          label: 'Bold',
          on: _has(Attribute.bold),
          onTap: () => _toggle(Attribute.bold),
        ),
        _Tool(
          letter: _Letter('I', italic: true),
          label: 'Italic',
          on: _has(Attribute.italic),
          onTap: () => _toggle(Attribute.italic),
        ),
        _Tool(
          letter: _Letter('U', underline: true),
          label: 'Underline',
          on: _has(Attribute.underline),
          onTap: () => _toggle(Attribute.underline),
        ),
        Tooltip(
          message: 'Ink: ${_ink.label}',
          child: InkResponse(
            onTap: () => setState(() => _choosingInk = true),
            radius: 24,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Center(child: _Drop(color: _ink.of(p), size: 22)),
            ),
          ),
        ),
        _Tool(
          letter: _Icon(Icons.checklist),
          label: 'Checklist',
          on: _isChecklist,
          onTap: () => _c.formatSelection(
            _isChecklist
                ? Attribute.clone(Attribute.list, null)
                : Attribute.unchecked,
          ),
        ),
      ],
    );
  }

  Widget _inks(QuirePalette p) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        for (final ink in PenInk.values)
          Semantics(
            button: true,
            selected: ink == _ink,
            label: ink.label,
            child: InkResponse(
              onTap: () {
                _c.formatSelection(ColorAttribute(ink.key));
                setState(() => _choosingInk = false);
              },
              radius: 24,
              child: SizedBox(
                width: 48,
                height: 48,
                child: Center(
                  child: _Drop(
                    color: ink.of(p),
                    size: 24,
                    ring: ink == _ink ? p.ink : null,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// What a tool shows: a Caslon letter or (for the checklist) an icon,
/// drawn in the given color.
abstract class _Glyph {
  const _Glyph();
  Widget build(Color color);
}

class _Letter extends _Glyph {
  const _Letter(
    this.text, {
    this.weight = 500,
    this.italic = false,
    this.underline = false,
  });

  final String text;
  final double weight;
  final bool italic;
  final bool underline;

  @override
  Widget build(Color color) => Text(
    text,
    style: QuireTheme.caslon(22, weight: weight, italic: italic, height: 1)
        .copyWith(
          color: color,
          decoration: underline ? TextDecoration.underline : null,
          decorationColor: color,
        ),
  );
}

class _Icon extends _Glyph {
  const _Icon(this.icon);

  final IconData icon;

  @override
  Widget build(Color color) => Icon(icon, color: color);
}

/// A tool in the strip. When on, it is drawn in full ink with a short
/// stitched underline, the world's own mark for "chosen".
class _Tool extends StatelessWidget {
  const _Tool({
    required this.letter,
    required this.label,
    required this.on,
    required this.onTap,
  });

  final _Glyph letter;
  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = QuirePalette.of(context);
    return Semantics(
      button: true,
      toggled: on,
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: InkResponse(
          onTap: onTap,
          radius: 24,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                letter.build(on ? p.ink : p.inkSoft),
                const SizedBox(height: 4),
                SizedBox(
                  width: 20,
                  height: 4,
                  child: on
                      ? StitchedThread(seed: label.length, color: p.ink)
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// An ink drop: the swatch for one ink.
class _Drop extends StatelessWidget {
  const _Drop({required this.color, required this.size, this.ring});

  final Color color;
  final double size;
  final Color? ring;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: ring == null ? null : Border.all(color: ring!, width: 2.5),
      ),
    );
  }
}
