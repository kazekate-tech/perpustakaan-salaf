// Membuat gambar pratinjau layar ke test_pratinjau/out/ (tidak dijalankan CI).
// Jalankan: dart run tools/build_db.dart && flutter test --update-goldens test_pratinjau
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:perpustakaan_salaf/data/repositori_kitab.dart';
import 'package:perpustakaan_salaf/main.dart';
import 'package:sqlite3/sqlite3.dart';

Future<void> muatFont(String keluarga, List<String> file) async {
  final l = FontLoader(keluarga);
  for (final f in file) {
    l.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
  }
  await l.load();
}

void main() {
  final mf =
      '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/sdk/flutter'}/bin/cache/artifacts/material_fonts';
  Future<void> muatSemua() async {
    await muatFont('Roboto', [
      '$mf/Roboto-Regular.ttf',
      '$mf/Roboto-Medium.ttf',
      '$mf/Roboto-Bold.ttf',
    ]);
    await muatFont('MaterialIcons', ['$mf/MaterialIcons-Regular.otf']);
    await muatFont('Amiri', [
      'assets/fonts/Amiri-Regular.ttf',
      'assets/fonts/Amiri-Bold.ttf',
    ]);
  }

  testWidgets('pratinjau', (t) async {
    await t.runAsync(muatSemua);
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3;
    final db = sqlite3.open('assets/db/kitab.db', mode: OpenMode.readOnly);
    await t.pumpWidget(
      AplikasiSalaf(bukaRepositori: () async => RepositoriKitab(db)),
    );
    await t.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('out/1-beranda.png'),
    );
    await t.tap(find.text('Aqidah'));
    await t.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('out/2-daftar-kitab.png'),
    );
    await t.tap(find.text('الأصول الثلاثة'));
    await t.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('out/3-daftar-isi.png'),
    );
    await t.tap(find.text('الأصل الأول'));
    await t.pump(const Duration(milliseconds: 600));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('out/4-ketuk-bab.png'),
    );
  });
}
