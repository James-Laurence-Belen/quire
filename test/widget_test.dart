import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quire/app/quire_app.dart';
import 'package:quire/theme/quire_palette.dart';
import 'package:quire/widgets/book_objects.dart';
import 'package:quire/widgets/spine.dart';

void main() {
  testWidgets('shelf shows the shelf, desk and ribbon', (tester) async {
    await tester.pumpWidget(const QuireApp());

    expect(find.text('Quire'), findsOneWidget);
    expect(find.text('Notebooks'), findsOneWidget);
    expect(find.text('Loose pages'), findsOneWidget);
    expect(find.bySemanticsLabel('New page or notebook'), findsOneWidget);
  });

  testWidgets('lamp switches to Lamplight', (tester) async {
    await tester.pumpWidget(const QuireApp());
    BuildContext ctx() => tester.element(find.text('Notebooks'));

    expect(QuirePalette.of(ctx()).paper, QuirePalette.daylight.paper);
    await tester.tap(find.byTooltip('Switch to Lamplight'));
    await tester.pumpAndSettle();
    expect(QuirePalette.of(ctx()).paper, QuirePalette.lamplight.paper);
  });

  test('roman numerals', () {
    expect(roman(4), 'IV');
    expect(roman(12), 'XII');
    expect(roman(23), 'XXIII');
    expect(roman(58), 'LVIII');
    expect(roman(0), '');
  });

  test('spine width grows with pages; sealed spines hide their size', () {
    expect(Spine.widthFor(0), Spine.minWidth);
    expect(Spine.widthFor(Spine.fullAt), Spine.maxWidth);
    expect(Spine.widthFor(12), lessThan(Spine.widthFor(23)));
    expect(Spine.widthFor(3, sealed: true), Spine.widthFor(90, sealed: true));
  });
}
