import 'package:flutter_test/flutter_test.dart';
import 'package:quire/app/quire_app.dart';

void main() {
  testWidgets('app starts on a page showing the name', (tester) async {
    await tester.pumpWidget(const QuireApp());

    expect(find.text('Quire'), findsOneWidget);
  });
}
