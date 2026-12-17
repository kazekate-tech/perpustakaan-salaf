// Membuat gambar pratinjau layar ke test_pratinjau/out/ (tidak dijalankan CI).
// Jalankan: dart run tools/build_db.dart && flutter test --update-goldens test_pratinjau
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:perpustakaan_salaf/data/layanan.dart';
import 'package:perpustakaan_salaf/data/repositori_kitab.dart';
import 'package:perpustakaan_salaf/data/repositori_pengguna.dart';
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
    await muatFont('Scheherazade New', [
      'assets/fonts/ScheherazadeNew-Regular.ttf',
      'assets/fonts/ScheherazadeNew-Bold.ttf',
    ]);
  }

  testWidgets('pratinjau', (t) async {
    await t.runAsync(muatSemua);
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3;
    final layanan = Layanan(
      kitab: RepositoriKitab(
        sqlite3.open('assets/db/kitab.db', mode: OpenMode.readOnly),
      ),
      pengguna: RepositoriPengguna(sqlite3.openInMemory()),
    );
    Future<void> foto(String nama) => expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('out/$nama.png'),
    );

    await t.pumpWidget(AplikasiSalaf(bukaLayanan: () async => layanan));
    await t.pumpAndSettle();
    await foto('1-beranda');
    await t.tap(find.byKey(const Key('buka-tentang')));
    await t.pumpAndSettle();
    await foto('13-tentang');
    await t.pageBack();
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('buka-pencarian')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('kolom-cari')), 'الطاغوت');
    await t.pumpAndSettle();
    await foto('8-pencarian');
    await t.tap(find.byType(InkWell).at(1));
    await t.pumpAndSettle();
    await foto('9-pembaca-sorot');
    await t.pageBack();
    await t.pumpAndSettle();
    await t.pageBack();
    await t.pumpAndSettle();
    await t.tap(find.text('Aqidah'));
    await t.pumpAndSettle();
    await foto('2-daftar-kitab');
    await t.tap(find.text('الأصول الثلاثة'));
    await t.pumpAndSettle();
    await foto('3-daftar-isi');
    await t.tap(find.text('الأصل الأول'));
    await t.pumpAndSettle();
    await foto('4-pembaca');
    await t.longPress(find.byKey(const Key('paragraf-22')));
    await t.pumpAndSettle();
    await foto('10-aksi-paragraf');
    await t.tap(find.byKey(const Key('aksi-bookmark')));
    await t.pumpAndSettle();
    await t.longPress(find.byKey(const Key('paragraf-21')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('aksi-catatan')));
    await t.pumpAndSettle();
    await t.enterText(
      find.byKey(const Key('kolom-catatan')),
      'Hafalkan tiga pertanyaan ini bersama anak-anak.',
    );
    await t.tap(find.byKey(const Key('simpan-catatan')));
    await t.pump(const Duration(seconds: 5)); // tunggu snackbar hilang
    await t.pumpAndSettle();
    await foto('11-pembaca-tanda');
    // Periksa: setelah digeser, posisi baca ikut tersimpan (bukan paragraf 1).
    await t.drag(find.byType(SingleChildScrollView), const Offset(0, -1500));
    await t.pumpAndSettle();
    final nomor = layanan.pengguna.posisi('ushul-tsalatsah')!.nomor;
    expect(nomor, greaterThan(21), reason: 'posisi setelah digeser: $nomor');
    // ignore: avoid_print
    print('Posisi tersimpan setelah digeser: paragraf $nomor');
    await t.drag(find.byType(SingleChildScrollView), const Offset(0, 3000));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tombol-pengaturan')));
    await t.pumpAndSettle();
    await foto('5-pengaturan');
    await t.tap(find.byKey(const Key('saklar-malam')));
    await t.pumpAndSettle();
    await t.tapAt(const Offset(180, 100)); // tutup lembar pengaturan
    await t.pumpAndSettle();
    await foto('6-pembaca-malam');
    await t.pageBack();
    await t.pumpAndSettle();
    await t.pageBack();
    await t.pumpAndSettle();
    await t.pageBack();
    await t.pumpAndSettle();
    await foto('7-beranda-malam-lanjutkan');
    await t.tap(find.byKey(const Key('buka-tanda')));
    await t.pumpAndSettle();
    await foto('12-tanda-catatan-malam');
  });
}
