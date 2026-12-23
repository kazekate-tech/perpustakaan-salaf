import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:perpustakaan_salaf/core/teks_arab.dart';
import 'package:perpustakaan_salaf/data/kitab_data.dart';
import 'package:perpustakaan_salaf/data/layanan.dart';
import 'package:perpustakaan_salaf/fitur/tentang/tentang_page.dart';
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

/// Kitab yang judul babnya sudah bernomor sendiri (seperti Riyadhus Shalihin).
final _kitabBernomor = KitabData.fromJson({
  'id': 'kitab-bernomor',
  'kategori': 'fiqih',
  'judul_ar': 'كتاب مرقم',
  'judul_id': 'Kitab Bernomor',
  'penulis_ar': 'مؤلف الاختبار',
  'penulis_id': 'Penulis Uji',
  'sumber': 'Data uji buatan sendiri',
  'lisensi': 'Domain publik',
  'bab': [
    {
      'judul': 'مقدمة المؤلف',
      'segmen': ['نص المقدمة'],
    },
    {
      'judul': '1 - باب أول',
      'segmen': ['نص الباب الأول'],
    },
    {
      'judul': 'كتاب الأدب • 2 - باب ثان',
      'segmen': ['نص الباب الثاني'],
    },
  ],
}, asal: 'kitab-bernomor');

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

    testWidgets('judul bab bernomor: nomor yang tampil sama dengan di judul', (
      t,
    ) async {
      await bukaAplikasi(t, layananUji(tambahan: [_kitabBernomor]));
      await t.tap(find.text('Fiqih'));
      await t.pumpAndSettle();
      await t.tap(find.text('كتاب مرقم'));
      await t.pumpAndSettle();
      expect(find.widgetWithText(CircleAvatar, '1'), findsOneWidget);
      expect(find.widgetWithText(CircleAvatar, '2'), findsOneWidget);
      expect(find.widgetWithText(CircleAvatar, '3'), findsNothing);

      await t.tap(find.text('مقدمة المؤلف'));
      await t.pumpAndSettle();
      expect(find.text('Mukadimah'), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();
      expect(find.text('Lanjutkan membaca (mukadimah)'), findsOneWidget);

      await t.tap(find.text('كتاب الأدب • 2 - باب ثان'));
      await t.pumpAndSettle();
      expect(find.text('Bab 2 dari 2'), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();
      expect(find.text('Lanjutkan membaca (bab 2)'), findsOneWidget);
    });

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

  group('Pencarian', () {
    Future<void> bukaCari(WidgetTester t) async {
      await bukaAplikasi(t);
      await t.tap(find.byKey(const Key('buka-pencarian')));
      await t.pumpAndSettle();
    }

    Future<void> ketik(WidgetTester t, String kata) async {
      await t.enterText(find.byKey(const Key('kolom-cari')), kata);
      await t.pumpAndSettle();
    }

    List<TextSpan> spanSorot(WidgetTester t) => [
      for (final w in t.widgetList<TeksArabSorot>(find.byType(TeksArabSorot)))
        for (final r in w.rentang)
          TextSpan(text: w.teks.substring(r.awal, r.akhir)),
    ];

    testWidgets('dari Beranda: petunjuk tampil sebelum mengetik', (t) async {
      await bukaCari(t);
      expect(find.text('Cari di semua kitab'), findsOneWidget);
      expect(find.textContaining('tanpa harakat'), findsOneWidget);
    });

    testWidgets('kurang dari 3 huruf: minta 3 huruf', (t) async {
      await bukaCari(t);
      await ketik(t, 'ال');
      expect(find.text('Ketik minimal 3 huruf Arab.'), findsOneWidget);
    });

    testWidgets('tidak ditemukan: pesan ramah', (t) async {
      await bukaCari(t);
      await ketik(t, 'زكاة');
      expect(find.textContaining('Tidak ditemukan'), findsOneWidget);
    });

    testWidgets('potongan kata tanpa harakat: hasil + kata ditandai', (
      t,
    ) async {
      await bukaCari(t);
      await ketik(t, 'نيات');
      expect(find.text('1 hasil'), findsOneWidget);
      expect(find.text('كتاب الاختبار • الباب الأول'), findsOneWidget);
      expect(spanSorot(t).map((s) => s.text), ['نِّيَّاتِ']);
    });

    testWidgets('kata berharakat juga ketemu', (t) async {
      await bukaCari(t);
      await ketik(t, 'الصَّلَاةُ');
      expect(find.text('1 hasil'), findsOneWidget);
      expect(find.text('كتاب الاختبار • الباب الثاني'), findsOneWidget);
    });

    testWidgets('ketuk hasil → pembaca di bab itu, kata ditandai', (t) async {
      final layanan = layananUji();
      await bukaAplikasi(t, layanan);
      await t.tap(find.byKey(const Key('buka-pencarian')));
      await t.pumpAndSettle();
      await ketik(t, 'الدين');
      await t.tap(find.text('كتاب الاختبار • الباب الثاني'));
      await t.pumpAndSettle();
      expect(find.text('Bab 2 dari 2'), findsOneWidget);
      expect(spanSorot(t).map((s) => s.text), ['الدين']);
      expect(layanan.pengguna.posisi('kitab-uji')!.nomor, 3);
      // Pindah bab: tanda hilang.
      await t.tap(find.byKey(const Key('bab-sebelumnya')));
      await t.pumpAndSettle();
      expect(spanSorot(t), isEmpty);
    });

    testWidgets('tombol hapus mengosongkan kolom', (t) async {
      await bukaCari(t);
      await ketik(t, 'نيات');
      await t.tap(find.byKey(const Key('hapus-kata')));
      await t.pumpAndSettle();
      expect(find.textContaining('tanpa harakat'), findsOneWidget);
      expect(find.text('1 hasil'), findsNothing);
    });
  });

  group('Tanda & catatan', () {
    Future<Layanan> bukaBab1Dengan(WidgetTester t) async {
      final layanan = layananUji();
      await bukaAplikasi(t, layanan);
      await _bukaBab1(t);
      return layanan;
    }

    Future<void> tekanLama(WidgetTester t, int nomor) async {
      await t.longPress(find.byKey(Key('paragraf-$nomor')));
      await t.pumpAndSettle();
    }

    testWidgets('tekan lama → tandai → garis emas, tersimpan; lepas lagi', (
      t,
    ) async {
      final l = await bukaBab1Dengan(t);
      await tekanLama(t, 2);
      expect(find.text('Tandai paragraf ini'), findsOneWidget);
      await t.tap(find.byKey(const Key('aksi-bookmark')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('garis-tanda-2')), findsOneWidget);
      expect(find.text('Paragraf ditandai'), findsOneWidget);
      expect(l.pengguna.adaBookmark('kitab-uji', 2), isTrue);

      await tekanLama(t, 2);
      expect(find.text('Hapus tanda'), findsOneWidget);
      await t.tap(find.byKey(const Key('aksi-bookmark')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('garis-tanda-2')), findsNothing);
      expect(l.pengguna.adaBookmark('kitab-uji', 2), isFalse);
    });

    testWidgets('tulis catatan, ubah lewat ketuk kotak, lalu hapus', (t) async {
      final l = await bukaBab1Dengan(t);
      await tekanLama(t, 1);
      await t.tap(find.byKey(const Key('aksi-catatan')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('kolom-catatan')), 'Hafalkan');
      await t.tap(find.byKey(const Key('simpan-catatan')));
      await t.pumpAndSettle();
      expect(find.text('Hafalkan'), findsOneWidget);
      expect(l.pengguna.catatan('kitab-uji', 1), 'Hafalkan');

      await t.tap(find.byKey(const Key('catatan-1')));
      await t.pumpAndSettle();
      expect(find.text('Ubah catatan'), findsOneWidget);
      await t.enterText(find.byKey(const Key('kolom-catatan')), 'Sudah hafal');
      await t.tap(find.byKey(const Key('simpan-catatan')));
      await t.pumpAndSettle();
      expect(find.text('Sudah hafal'), findsOneWidget);

      await t.tap(find.byKey(const Key('catatan-1')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('hapus-catatan')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('catatan-1')), findsNothing);
      expect(l.pengguna.catatan('kitab-uji', 1), isNull);
    });

    testWidgets('batal menulis catatan: tidak ada yang tersimpan', (t) async {
      final l = await bukaBab1Dengan(t);
      await tekanLama(t, 1);
      await t.tap(find.byKey(const Key('aksi-catatan')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('kolom-catatan')), 'x');
      await t.tap(find.text('Batal'));
      await t.pumpAndSettle();
      expect(l.pengguna.catatan('kitab-uji', 1), isNull);
    });

    testWidgets('salin teks paragraf', (t) async {
      String? disalin;
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            disalin = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      addTearDown(
        () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await bukaBab1Dengan(t);
      await tekanLama(t, 2);
      await t.tap(find.byKey(const Key('aksi-salin')));
      await t.pumpAndSettle();
      expect(disalin, 'إِنَّمَا الْأَعْمَالُ بِالنِّيَّاتِ');
      expect(find.text('Teks disalin'), findsOneWidget);
    });

    testWidgets('Beranda → Tanda & Catatan: kosong, pesan petunjuk', (t) async {
      await bukaAplikasi(t);
      expect(
        find.text('Tekan lama paragraf saat membaca untuk menandai'),
        findsOneWidget,
      );
      await t.tap(find.byKey(const Key('buka-tanda')));
      await t.pumpAndSettle();
      expect(
        find.textContaining('Belum ada tanda atau catatan'),
        findsOneWidget,
      );
    });

    testWidgets('daftar: urut terbaru, ketuk → buka paragraf, hapus', (
      t,
    ) async {
      final l = layananUji();
      l.pengguna.aturBookmark('kitab-uji', 1, true);
      l.pengguna.simpanCatatan('kitab-uji', 3, 'Penting');
      l.pengguna.aturBookmark('kitab-lama', 9, true); // kitab sudah tidak ada
      await bukaAplikasi(t, l);
      expect(find.text('3 paragraf tersimpan'), findsOneWidget);
      await t.tap(find.byKey(const Key('buka-tanda')));
      await t.pumpAndSettle();

      expect(find.text('Penting'), findsOneWidget);
      expect(find.text('كتاب الاختبار • الباب الثاني'), findsOneWidget);
      expect(find.text('كتاب الاختبار • الباب الأول'), findsOneWidget);
      expect(find.textContaining('sudah tidak ada'), findsOneWidget);

      await t.tap(find.text('كتاب الاختبار • الباب الثاني'));
      await t.pumpAndSettle();
      expect(find.text('Bab 2 dari 2'), findsOneWidget);
      expect(find.byKey(const Key('catatan-3')), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();

      await t.tap(find.byKey(const Key('hapus-tanda-kitab-lama-9')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('konfirmasi-hapus')));
      await t.pumpAndSettle();
      expect(find.textContaining('sudah tidak ada'), findsNothing);
      expect(l.pengguna.jumlahTanda(), 2);

      await t.pageBack();
      await t.pumpAndSettle();
      expect(find.text('2 paragraf tersimpan'), findsOneWidget);
    });
  });

  group('Tentang', () {
    testWidgets('Beranda → Tentang: sumber & lisensi tiap kitab tampil', (
      t,
    ) async {
      await bukaAplikasi(t);
      await t.tap(find.byKey(const Key('buka-tentang')));
      await t.pumpAndSettle();
      expect(find.text('Tentang aplikasi'), findsOneWidget);
      expect(find.byKey(const Key('sumber-kitab-uji')), findsOneWidget);
      expect(
        find.text('Sumber: Data uji buatan sendiri', findRichText: true),
        findsOneWidget,
      );
      await t.scrollUntilVisible(
        find.byKey(const Key('lisensi-lengkap')),
        300,
        scrollable: find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.textContaining('SIL Open Font License'), findsOneWidget);
      // Kedua sumber teks disebut beserta alamat lisensinya.
      for (final lisensi in [
        'Wikisource Arab (ar.wikisource.org)',
        'https://creativecommons.org/licenses/by-sa/4.0/',
        'OpenITI (github.com/OpenITI)',
        'https://creativecommons.org/licenses/by-nc-sa/4.0/',
      ]) {
        expect(find.textContaining(lisensi), findsOneWidget, reason: lisensi);
      }
    });

    test('versiAplikasi sama dengan version di pubspec.yaml', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      final versi = RegExp(
        r'^version:\s*([^+\s]+)',
        multiLine: true,
      ).firstMatch(pubspec)!.group(1);
      expect(versiAplikasi, versi);
    });
  });
}
