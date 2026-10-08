import 'package:flutter/material.dart';

/// Colors for one light mode. Two instances exist: [QuirePalette.daylight]
/// and [QuirePalette.lamplight]. Widgets read the active one with
/// `QuirePalette.of(context)`.
@immutable
class QuirePalette extends ThemeExtension<QuirePalette> {
  const QuirePalette({
    required this.box,
    required this.onBox,
    required this.ground,
    required this.onGround,
    required this.onGroundSoft,
    required this.card,
    required this.ink,
    required this.inkSoft,
    required this.headRule,
    required this.ruling,
    required this.stamp,
    required this.seal,
    required this.sealInk,
    required this.steel,
    required this.shadow,
    required this.fab,
    required this.onFab,
    required this.night,
  });

  /// The card box: app bar and shell.
  final Color box;
  final Color onBox;

  /// Inside of the box, behind the cards, and the text set directly on it.
  final Color ground;
  final Color onGround;
  final Color onGroundSoft;

  /// Index card stock.
  final Color card;
  final Color ink;
  final Color inkSoft;

  /// The red line across the head of every card.
  final Color headRule;

  /// Pale blue ruled lines.
  final Color ruling;

  /// Violet rubber-stamp ink for dates.
  final Color stamp;

  /// Wax seal. Used for seals and nothing else.
  final Color seal;
  final Color sealInk;

  /// Binder rings and paperclips.
  final Color steel;
  final Color shadow;

  /// The primary action. Holds 3:1 against both the ground and the cards.
  final Color fab;
  final Color onFab;

  /// Whether card stocks and guide tabs use their night values.
  final bool night;

  static const daylight = QuirePalette(
    box: Color(0xFF1E5B57),
    onBox: Color(0xFFF2F7F5),
    ground: Color(0xFFDCE7E4),
    onGround: Color(0xFF1E1B18),
    onGroundSoft: Color(0xFF4F5653),
    card: Color(0xFFFBFBF8),
    ink: Color(0xFF1E1B18),
    inkSoft: Color(0xFF5A5650),
    headRule: Color(0xFFD8343F),
    ruling: Color(0xFFB9D3EC),
    stamp: Color(0xFF5A3E9B),
    seal: Color(0xFF7E1F2A),
    sealInk: Color(0xFFF3D9D3),
    steel: Color(0xFF7C878A),
    shadow: Color(0x2E0B2A27),
    fab: Color(0xFF1E5B57),
    onFab: Color(0xFFF2F7F5),
    night: false,
  );

  /// Night: the open card box itself is the ground; cards are dark stock
  /// lifted off it.
  static const lamplight = QuirePalette(
    box: Color(0xFF1E5B57),
    onBox: Color(0xFFEEF3F1),
    ground: Color(0xFF1E5B57),
    onGround: Color(0xFFF0F4F2),
    onGroundSoft: Color(0xFFC9D6D2),
    card: Color(0xFF123A37),
    ink: Color(0xFFE9EDE9),
    inkSoft: Color(0xFFAFC0BB),
    headRule: Color(0xFFDB7378),
    ruling: Color(0xFF2B5A60),
    stamp: Color(0xFFBFAEF0),
    seal: Color(0xFF9A2B37),
    sealInk: Color(0xFFF3D9D3),
    steel: Color(0xFF9AA7AA),
    shadow: Color(0x59000000),
    fab: Color(0xFFE9E4D6),
    onFab: Color(0xFF123A37),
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
      box: mix(box, other.box),
      onBox: mix(onBox, other.onBox),
      ground: mix(ground, other.ground),
      onGround: mix(onGround, other.onGround),
      onGroundSoft: mix(onGroundSoft, other.onGroundSoft),
      card: mix(card, other.card),
      ink: mix(ink, other.ink),
      inkSoft: mix(inkSoft, other.inkSoft),
      headRule: mix(headRule, other.headRule),
      ruling: mix(ruling, other.ruling),
      stamp: mix(stamp, other.stamp),
      seal: mix(seal, other.seal),
      sealInk: mix(sealInk, other.sealInk),
      steel: mix(steel, other.steel),
      shadow: mix(shadow, other.shadow),
      fab: mix(fab, other.fab),
      onFab: mix(onFab, other.onFab),
      night: t < 0.5 ? night : other.night,
    );
  }
}

/// The eight card stocks a notebook cover can be. Day stocks carry dark
/// ink; night stocks are the same hues at low value and carry light ink.
/// Both pass 4.5:1.
enum CardStock {
  canary('Canary', Color(0xFFF2D23C), Color(0xFF6E5E16)),
  tangerine('Tangerine', Color(0xFFF2A541), Color(0xFF7A4C17)),
  salmon('Salmon', Color(0xFFF08A6C), Color(0xFF7E3B2C)),
  rose('Rose', Color(0xFFEE9BB5), Color(0xFF7A3A50)),
  lilac('Lilac', Color(0xFFB9A3E3), Color(0xFF4E3F7A)),
  sky('Sky', Color(0xFF7FB6E8), Color(0xFF2C5378)),
  mint('Mint', Color(0xFF7FCFA8), Color(0xFF255E48)),
  kraft('Kraft', Color(0xFFC9A06A), Color(0xFF634A2A));

  const CardStock(this.label, this.day, this.nightColor);

  final String label;
  final Color day;
  final Color nightColor;

  static const _dayInk = Color(0xFF1E1B18);
  static const _nightInk = Color(0xFFF2EFE8);

  Color cover(QuirePalette p) => p.night ? nightColor : day;
  Color inkOn(QuirePalette p) => p.night ? _nightInk : _dayInk;
}

/// Guide-card colors for tags. Each tag also owns a fixed cut position,
/// so the same tag starts in the same column across a stack.
enum GuideColor {
  manila(
    Color(0xFFE9D29A),
    Color(0xFF6E5A24),
    Color(0xFF5E4E22),
    Color(0xFFF3E7C2),
  ),
  pink(
    Color(0xFFF4C2CF),
    Color(0xFF7A3A4B),
    Color(0xFF6B3444),
    Color(0xFFF7D9E1),
  ),
  blue(
    Color(0xFFBFD8F2),
    Color(0xFF2E5378),
    Color(0xFF2B4A6B),
    Color(0xFFD6E6F7),
  ),
  green(
    Color(0xFFC6E5C3),
    Color(0xFF2F5E2C),
    Color(0xFF2E5530),
    Color(0xFFD7EED5),
  ),
  lilac(
    Color(0xFFDCCFF1),
    Color(0xFF4F3C7A),
    Color(0xFF46386E),
    Color(0xFFE6DDF7),
  ),
  peach(
    Color(0xFFF6CDA9),
    Color(0xFF7A4A22),
    Color(0xFF6B4426),
    Color(0xFFF8DEC8),
  );

  const GuideColor(this.dayFill, this.dayText, this.nightFill, this.nightText);

  final Color dayFill;
  final Color dayText;
  final Color nightFill;
  final Color nightText;

  Color fill(QuirePalette p) => p.night ? nightFill : dayFill;
  Color text(QuirePalette p) => p.night ? nightText : dayText;
}
