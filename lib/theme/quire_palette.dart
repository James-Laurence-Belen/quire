import 'package:flutter/material.dart';

/// Colors for one light mode (docs/design/07-design-system.md).
/// Read the active one with `QuirePalette.of(context)`.
@immutable
class QuirePalette extends ThemeExtension<QuirePalette> {
  const QuirePalette({
    required this.paper,
    required this.paperRaised,
    required this.ink,
    required this.inkSoft,
    required this.rule,
    required this.marginLine,
    required this.thread,
    required this.brass,
    required this.brassLit,
    required this.seal,
    required this.sealInk,
    required this.shelf,
    required this.shelfEdge,
    required this.shadow,
    required this.glow,
    required this.vignette,
    required this.desk,
    required this.deskLip,
    required this.onBrass,
    required this.wall,
    required this.wallPrint,
    required this.grain,
    required this.night,
  });

  /// The room's wall: by day a warm paper a step deeper than the sheets,
  /// printed like a book's endpaper; by night the walnut room.
  final Color wall;

  /// The endpaper print (lattice and fleurons); none by night.
  final Color wallPrint;

  /// The paper's fibre: specks at most 3% (docs/design/07 §7.6).
  final Color grain;

  /// Lamplight's darker room edges; none by day.
  final Color vignette;

  /// The desk below the shelves: its own plane, with a front lip.
  final Color desk;
  final Color deskLip;

  /// Text and icons on brass (the ribbon).
  final Color onBrass;

  final Color paper;
  final Color paperRaised;
  final Color ink;
  final Color inkSoft;

  /// Lines on the paper.
  final Color rule;

  /// Faded-rose ledger margin line. Never seal red.
  final Color marginLine;

  /// Binding thread: the only divider.
  final Color thread;

  /// Hardware only: paperclip, lamp, ribbon, frames.
  final Color brass;

  /// The lamp when it is on.
  final Color brassLit;

  /// Wax seals and nothing else.
  final Color seal;
  final Color sealInk;

  /// Shelf boards: the plank face and its darker front edge.
  final Color shelf;
  final Color shelfEdge;
  final Color shadow;

  /// Lamplight's amber glow from above; none by day.
  final Color glow;

  /// Whether cloth and tabs use their night values.
  final bool night;

  static const daylight = QuirePalette(
    paper: Color(0xFFEADFCB),
    paperRaised: Color(0xFFF1E8D6),
    ink: Color(0xFF2B211A),
    inkSoft: Color(0xFF6A5A4A),
    rule: Color(0x38785A37),
    marginLine: Color(0x66B06060),
    thread: Color(0xFF8C7558),
    brass: Color(0xFF8E6E2F),
    brassLit: Color(0xFF8E6E2F),
    seal: Color(0xFF8A1F24),
    sealInk: Color(0xFFF0D9B8),
    shelf: Color(0xFFB89A6E),
    shelfEdge: Color(0xFF8F7550),
    shadow: Color(0x40281A0C),
    glow: Color(0x00FFF9EC),
    vignette: Color(0x005E3F1E),
    desk: Color(0xFFD9C8A8),
    deskLip: Color(0xFFB59C74),
    onBrass: Color(0xFFF7F0E2),
    wall: Color(0xFFE9DDC5),
    wallPrint: Color(0xBFF4ECDC),
    grain: Color(0x0F2B211A),
    night: false,
  );

  static const lamplight = QuirePalette(
    paper: Color(0xFF1C140F),
    paperRaised: Color(0xFF2A1F17),
    ink: Color(0xFFEADBC3),
    inkSoft: Color(0xFFB8A487),
    rule: Color(0x1FEADBC3),
    marginLine: Color(0x4DC87873),
    thread: Color(0xFF9C8566),
    brass: Color(0xFFC9A45C),
    brassLit: Color(0xFFF0B85A),
    seal: Color(0xFFA0262C),
    sealInk: Color(0xFFF0D9B8),
    shelf: Color(0xFF4A3524),
    shelfEdge: Color(0xFF33241A),
    shadow: Color(0x80000000),
    glow: Color(0x38ECA450),
    vignette: Color(0x59000000),
    desk: Color(0xFF261A12),
    deskLip: Color(0xFF3A2819),
    onBrass: Color(0xFF1C140F),
    wall: Color(0xFF1C140F),
    wallPrint: Color(0x00F4ECDC),
    grain: Color(0x00EADBC3),
    night: true,
  );

  static QuirePalette of(BuildContext context) =>
      Theme.of(context).extension<QuirePalette>()!;

  @override
  QuirePalette copyWith() => this;

  @override
  QuirePalette lerp(QuirePalette? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return QuirePalette(
      paper: mix(paper, other.paper),
      paperRaised: mix(paperRaised, other.paperRaised),
      ink: mix(ink, other.ink),
      inkSoft: mix(inkSoft, other.inkSoft),
      rule: mix(rule, other.rule),
      marginLine: mix(marginLine, other.marginLine),
      thread: mix(thread, other.thread),
      brass: mix(brass, other.brass),
      brassLit: mix(brassLit, other.brassLit),
      seal: mix(seal, other.seal),
      sealInk: mix(sealInk, other.sealInk),
      shelf: mix(shelf, other.shelf),
      shelfEdge: mix(shelfEdge, other.shelfEdge),
      shadow: mix(shadow, other.shadow),
      glow: mix(glow, other.glow),
      vignette: mix(vignette, other.vignette),
      desk: mix(desk, other.desk),
      deskLip: mix(deskLip, other.deskLip),
      onBrass: mix(onBrass, other.onBrass),
      wall: mix(wall, other.wall),
      wallPrint: mix(wallPrint, other.wallPrint),
      grain: mix(grain, other.grain),
      night: t < 0.5 ? night : other.night,
    );
  }
}

/// The eight bookcloths a notebook can be bound in. Gold-foil titles pass
/// 4.5:1 on every cloth, day and night.
enum Cloth {
  bottleGreen('Bottle green', Color(0xFF2F4A3A), Color(0xFF263D30)),
  burgundy('Burgundy', Color(0xFF5E2330), Color(0xFF4E1D28)),
  tobacco('Tobacco', Color(0xFF5E4128), Color(0xFF4F3622)),
  slate('Slate', Color(0xFF3B444D), Color(0xFF313941)),
  navy('Navy', Color(0xFF26324A), Color(0xFF1F2A3E)),
  moss('Moss', Color(0xFF3A4728), Color(0xFF303B21)),
  plum('Plum', Color(0xFF4A2742), Color(0xFF3E2037)),
  charcoal('Charcoal', Color(0xFF2E2C2A), Color(0xFF262422));

  const Cloth(this.label, this.day, this.nightColor);

  final String label;
  final Color day;
  final Color nightColor;

  static const foil = Color(0xFFD6B26A);
  static const foilNight = Color(0xFFDDBB76);

  Color of(QuirePalette p) => p.night ? nightColor : day;
  static Color foilOf(QuirePalette p) => p.night ? foilNight : foil;
}

/// The five inks a user can write with (docs/design/07 §7.1). No red ink:
/// red belongs to seals. A page stores an ink by its [key]; each ink has a
/// night value so it stays readable by Lamplight.
enum PenInk {
  ironBlack('Iron black', null, Color(0xFF2B211A), Color(0xFFEADBC3)),
  blueBlack('Blue-black', '#24324F', Color(0xFF24324F), Color(0xFFA9BCE0)),
  sepia('Sepia', '#6B4A2B', Color(0xFF6B4A2B), Color(0xFFD7AF86)),
  bottleGreen('Bottle green', '#2E5A3F', Color(0xFF2E5A3F), Color(0xFF94C9A5)),
  fadedViolet('Faded violet', '#5B4A78', Color(0xFF5B4A78), Color(0xFFC2AEE3));

  const PenInk(this.label, this.key, this.day, this.nightColor);

  final String label;

  /// Stored value; null is the default ink (no color attribute).
  final String? key;
  final Color day;
  final Color nightColor;

  Color of(QuirePalette p) => p.night ? nightColor : day;

  static PenInk fromKey(String? key) => PenInk.values.firstWhere(
    (i) => i.key == key,
    orElse: () => PenInk.ironBlack,
  );
}

/// Tag tab colors: muted by day with ink text, deep by night with light text.
enum TabColor {
  ochre(Color(0xFFDDBF8A), Color(0xFF6E5532)),
  sage(Color(0xFFB9C7A8), Color(0xFF4A5A40)),
  rose(Color(0xFFDDB1A4), Color(0xFF6E4036)),
  slateBlue(Color(0xFFB6C0CF), Color(0xFF43506A)),
  lavender(Color(0xFFCBBFDB), Color(0xFF54476E)),
  clay(Color(0xFFD2A98E), Color(0xFF6A4530));

  const TabColor(this.dayFill, this.nightFill);

  final Color dayFill;
  final Color nightFill;

  Color fill(QuirePalette p) => p.night ? nightFill : dayFill;
  Color text(QuirePalette p) =>
      p.night ? const Color(0xFFF1E4CC) : const Color(0xFF2B211A);
}
