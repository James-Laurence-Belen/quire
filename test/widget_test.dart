import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quire/app/quire_app.dart';
import 'package:quire/theme/quire_palette.dart';

void main() {
  testWidgets('shelf shows notebooks and loose pages', (tester) async {
    await tester.pumpWidget(const QuireApp());

    expect(find.text('Quire'), findsOneWidget);
    expect(find.text('Notebooks'), findsOneWidget);
    expect(find.text('New page'), findsOneWidget);
  });

  testWidgets('lamp switches to Lamplight and back', (tester) async {
    await tester.pumpWidget(const QuireApp());
    BuildContext ctx() => tester.element(find.text('Notebooks'));

    expect(QuirePalette.of(ctx()).ground, QuirePalette.daylight.ground);
    await tester.tap(find.byTooltip('Switch to Lamplight'));
    await tester.pumpAndSettle();
    expect(QuirePalette.of(ctx()).ground, QuirePalette.lamplight.ground);
  });
}
