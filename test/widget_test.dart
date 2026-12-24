import 'package:flutter_test/flutter_test.dart';

import 'package:kayp_esyaa/main.dart';

void main() {
  testWidgets('Ana sayfa açılıyor', (WidgetTester tester) async {
    await tester.pumpWidget(const KayipEsyaApp());

    expect(find.text('Kayıp Eşya'), findsOneWidget);
  });
}