import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:perpustakaan_salaf/core/teks_arab.dart';

void main() {
  testWidgets(
    'TeksArab: RTL, rata kanan, font Amiri, gaya tambahan tetap berlaku',
    (t) async {
      await t.pumpWidget(
        const MaterialApp(
          home: TeksArab('بسم الله', style: TextStyle(fontSize: 30)),
        ),
      );
      final teks = t.widget<Text>(find.text('بسم الله'));
      expect(teks.textDirection, TextDirection.rtl);
      expect(teks.textAlign, TextAlign.right);
      expect(teks.style!.fontFamily, fontArab);
      expect(teks.style!.fontSize, 30);
    },
  );
}
