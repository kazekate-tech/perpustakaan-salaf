import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:perpustakaan_salaf/data/repositori_pengguna.dart';
import 'package:perpustakaan_salaf/main.dart';
import 'package:sqlite3/sqlite3.dart';

import 'bantuan_uji.dart';

Future<void> _bukaKitabUji(WidgetTester t) async {
  await t.tap(find.text('Hadits'));
  await t.pumpAndSettle();
  await t.tap(find.text('كتاب الاختبار'));
  await t.pumpAndSettle();
}

Future<void> _bukaBab1(WidgetTester t) async {
  await _bukaKitabUji(t);
  await t.tap(find.text('الباب الأول'));
  await t.pumpAndSettle();
}

bool _aktif(WidgetTester t, String key) =>
    t.widget<ButtonStyleButton>(find.byKey(Key(key))).onPressed != null;

void main() {
  group('Beranda & daftar', () {
    testWidgets('Beranda menampilkan nama aplikasi dan 6 kategori', (t) async {
      await bukaAplikasi(t);
      expect(find.text('Perpustakaan Kitab Salaf'), findsOneWidget);
      expect(find.text('مكتبة كتب السلف'), findsOneWidget);
      for (final nama in [
        'Aqidah', 'Hadits', 'Fiqih', 'Adab & Akhlak', 'Tafsir', 'Sirah', //
      ]) {
        expect(find.text(nama), findsOneWidget);
      }
      expect(find.text('1 kitab'), findsOneWidget);
      expect(find.text('Lanjutkan bacaan'), findsNothing);
    });

    testWidgets('Beranda → Hadits → kitab → daftar bab', (t) async {
      await bukaAplikasi(t);
      await t.tap(find.text('Hadits'));
      await t.pumpAndSettle();
      expect(find.text('Kitab Uji'), findsOneWidget);
      expect(find.textContaining('w. 676 H / 1277 M'), findsOneWidget);
      await t.tap(find.text('كتاب الاختبار'));
      await t.pumpAndSettle();
      expect(find.text('الباب الأول'), findsOneWidget);
      expect(find.text('2 paragraf'), findsOneWidget);
      expect(find.textContaining('Data uji buatan sendiri'), findsOneWidget);
    });

    testWidgets('kategori tanpa kitab menampilkan pesan ramah', (t) async {
      await bukaAplikasi(t);
      await t.tap(find.text('Fiqih'));
      await t.pumpAndSettle();
      expect(find.textContaining('Belum ada kitab'), findsOneWidget);
    });

    testWidgets('database gagal dibuka: tampil pesan kesalahan', (t) async {
      layarHp(t);
      await t.pumpWidget(
        AplikasiSalaf(bukaLayanan: () async => throw Exception('rusak')),
      );
      await t.pumpAndSettle();
      expect(find.textContaining('Maaf'), findsOneWidget);
    });
  });

  group('Pembaca', () {
    testWidgets(
      'membuka bab: teks tampil; pindah bab; tombol nonaktif di ujung',
      (t) async {
        await bukaAplikasi(t);
        await _bukaBab1(t);
        expect(
          find.text('بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ'),
          findsOneWidget,
        );
        expect(
          find.text('إِنَّمَا الْأَعْمَالُ بِالنِّيَّاتِ'),
          findsOneWidget,
        );
        expect(find.text('Bab 1 dari 2'), findsOneWidget);
        expect(_aktif(t, 'bab-sebelumnya'), isFalse);
        expect(_aktif(t, 'bab-berikutnya'), isTrue);

        await t.tap(find.byKey(const Key('bab-berikutnya')));
        await t.pumpAndSettle();
        expect(find.text('الصلاة عماد الدين'), findsOneWidget);
        expect(find.text('Bab 2 dari 2'), findsOneWidget);
        expect(_aktif(t, 'bab-berikutnya'), isFalse);

        await t.tap(find.byKey(const Key('bab-sebelumnya')));
        await t.pumpAndSettle();
        expect(
          find.text('إِنَّمَا الْأَعْمَالُ بِالنِّيَّاتِ'),
          findsOneWidget,
        );
      },
    );

    testWidgets('ukuran huruf dan font bisa diubah, dan tersimpan', (t) async {
      final pengguna = RepositoriPengguna(sqlite3.openInMemory());
      await bukaAplikasi(t, layananUji(pengguna: pengguna));
      await _bukaBab1(t);
      Text teks() =>
          t.widget<Text>(find.text('إِنَّمَا الْأَعْمَالُ بِالنِّيَّاتِ'));
      expect(teks().style!.fontSize, ukuranHurufAwal);
      expect(teks().style!.fontFamily, 'Amiri');

      await t.tap(find.byKey(const Key('tombol-pengaturan')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('perbesar-huruf')));
      await t.tap(find.byKey(const Key('font-Scheherazade New')));
      await t.pumpAndSettle();

      expect(teks().style!.fontSize, ukuranHurufAwal + 2);
      expect(teks().style!.fontFamily, 'Scheherazade New');
      expect(pengguna.bacaPengaturan().ukuranHuruf, ukuranHurufAwal + 2);
    });

    testWidgets('mode malam berlaku di seluruh aplikasi', (t) async {
      await bukaAplikasi(t);
      await _bukaBab1(t);
      await t.tap(find.byKey(const Key('tombol-pengaturan')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('saklar-malam')));
      await t.pumpAndSettle();
      expect(
        t.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.dark,
      );
    });

    testWidgets('kembali ke Beranda: "Lanjutkan bacaan" membuka bab terakhir', (
      t,
    ) async {
      await bukaAplikasi(t);
      await _bukaBab1(t);
      await t.tap(find.byKey(const Key('bab-berikutnya')));
      await t.pumpAndSettle();

      // Kembali ke daftar isi: tombol lanjutkan muncul.
      await t.pageBack();
      await t.pumpAndSettle();
      expect(find.byKey(const Key('lanjutkan-kitab')), findsOneWidget);

      // Kembali ke Beranda.
      await t.pageBack();
      await t.pumpAndSettle();
      await t.pageBack();
      await t.pumpAndSettle();
      expect(find.text('Lanjutkan bacaan'), findsOneWidget);
      expect(find.text('الباب الثاني'), findsOneWidget);

      await t.tap(find.text('Lanjutkan bacaan'));
      await t.pumpAndSettle();
      expect(find.text('الصلاة عماد الدين'), findsOneWidget);
    });

    testWidgets('posisi tersimpan yang sudah tidak ada: kartu tidak tampil', (
      t,
    ) async {
      final pengguna = RepositoriPengguna(sqlite3.openInMemory())
        ..simpanPosisi('kitab-uji', 99)
        ..simpanPosisi('kitab-terhapus', 1);
      await bukaAplikasi(t, layananUji(pengguna: pengguna));
      expect(find.text('Lanjutkan bacaan'), findsNothing);
    });

    testWidgets('huruf terbesar tidak meluber', (t) async {
      final pengguna = RepositoriPengguna(sqlite3.openInMemory())
        ..simpanPengaturan(Pengaturan.awal.salin(ukuranHuruf: ukuranHurufMaks));
      await bukaAplikasi(t, layananUji(pengguna: pengguna));
      await _bukaBab1(t);
      expect(t.takeException(), isNull);
    });
  });
}
