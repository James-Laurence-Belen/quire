// Renders Quire's launcher icon from the real wax seal and font.
// Run: flutter test tool/make_icon_test.dart  (writes build/icon/*.png;
// tool/make_icon.py then sizes them into Android and iOS icon assets).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quire/theme/quire_palette.dart';
import 'package:quire/theme/quire_theme.dart';
import 'package:quire/widgets/book_objects.dart';

void main() {
  testWidgets('render icon', (tester) async {
    await tester.runAsync(() async {
      final font = FontLoader('LibreCaslonText')
        ..addFont(rootBundle.load('assets/fonts/LibreCaslonText-Variable.ttf'));
      await font.load();
    });
    tester.view.physicalSize = const Size(1024, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Future<void> render(String name, Widget art) async {
      final key = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: QuireTheme.daylight(),
          home: Align(
            alignment: Alignment.topLeft,
            child: RepaintBoundary(key: key, child: art),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage();
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        Directory('build/icon').createSync(recursive: true);
        File('build/icon/$name.png').writeAsBytesSync(
          png!.buffer.asUint8List(),
        );
        image.dispose();
      });
    }

    // Adaptive foreground: the seal inside the launcher's safe zone.
    await render(
      'foreground',
      const SizedBox.square(
        dimension: 432,
        child: Center(child: WaxSeal(size: 196, semanticLabel: null)),
      ),
    );

    // Legacy square icon: the seal pressed on a sheet of Quire's paper.
    await render(
      'legacy',
      Builder(
        builder: (context) {
          final p = QuirePalette.of(context);
          return Container(
            width: 512,
            height: 512,
            decoration: BoxDecoration(
              color: p.paper,
              borderRadius: BorderRadius.circular(96),
            ),
            child: const Center(
              child: WaxSeal(size: 360, semanticLabel: null),
            ),
          );
        },
      ),
    );

    // iOS masks the corners itself: fill the entire square with opaque paper.
    await render(
      'ios',
      SizedBox.square(
        dimension: 1024,
        child: ColoredBox(
          color: QuirePalette.daylight.paper,
          child: const Center(child: WaxSeal(size: 720, semanticLabel: null)),
        ),
      ),
    );
  });
}
