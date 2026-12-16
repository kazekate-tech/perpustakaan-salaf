import 'package:flutter_test/flutter_test.dart';

import 'package:perpustakaan_salaf/main.dart';

void main() {
  testWidgets('Beranda menampilkan nama aplikasi Indonesia dan Arab',
      (WidgetTester tester) async {
    await tester.pumpWidget(const AplikasiSalaf());

    expect(find.text('Perpustakaan Kitab Salaf'), findsOneWidget);
    expect(find.text('مكتبة كتب السلف'), findsOneWidget);
  });
}
