import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:perpustakaan_salaf/core/arab_normal.dart';
import 'package:perpustakaan_salaf/data/impor_kitab.dart';
import 'package:perpustakaan_salaf/data/kitab_data.dart';
import 'package:sqlite3/sqlite3.dart';

Map<String, dynamic> _fixture() =>
    jsonDecode(File('test/fixtures/kitab_uji.json').readAsStringSync())
        as Map<String, dynamic>;

List<KategoriData> _kategori() =>
    (jsonDecode(File('data/kategori.json').readAsStringSync()) as List)
        .map((e) => KategoriData.fromJson(e as Map<String, dynamic>))
        .toList();

Database _imporFixture() {
  final db = sqlite3.openInMemory();
  imporKitab(db, _kategori(), [KitabData.fromJson(_fixture(), asal: 'uji')]);
  return db;
}

List<String> _cari(Database db, String kataKunci) => db
    .select(
      'SELECT s.teks_asli FROM segmen_fts f JOIN segmen s ON s.id = f.rowid '
      'WHERE segmen_fts MATCH ? ORDER BY s.id',
      ['"${normalisasiArab(kataKunci)}"'],
    )
    .map((r) => r['teks_asli'] as String)
    .toList();

void main() {
  group('imporKitab', () {
    test('menyimpan kategori, kitab, bab, dan segmen', () {
      final db = _imporFixture();
      expect(db.select('SELECT COUNT(*) n FROM kategori').first['n'], 6);
      final kitab = db.select('SELECT * FROM kitab').single;
      expect(kitab['id'], 'kitab-uji');
      expect(kitab['wafat_h'], 676);
      expect(kitab['lisensi'], 'Domain publik');
      expect(db.select('SELECT COUNT(*) n FROM bab').first['n'], 2);
      expect(
        db
            .select('SELECT nomor FROM segmen ORDER BY id')
            .map((r) => r['nomor']),
        [1, 2, 3],
      );
    });

    test('teks_asli disimpan utuh, teks_polos tanpa harakat', () {
      final db = _imporFixture();
      final s = db.select('SELECT * FROM segmen WHERE nomor = 2').single;
      expect(s['teks_asli'], 'إِنَّمَا الْأَعْمَالُ بِالنِّيَّاتِ');
      expect(s['teks_polos'], 'انما الاعمال بالنيات');
    });

    test('pencarian tanpa harakat menemukan teks berharakat', () {
      expect(_cari(_imporFixture(), 'الاعمال'), [
        'إِنَّمَا الْأَعْمَالُ بِالنِّيَّاتِ',
      ]);
    });

    test('pencarian berharakat menemukan teks tanpa harakat', () {
      expect(_cari(_imporFixture(), 'الصَّلَاةُ'), ['الصلاة عماد الدين']);
    });

    test('pencarian potongan kata (tanpa "ال" atau "بـ") tetap ketemu', () {
      expect(_cari(_imporFixture(), 'نيات'), [
        'إِنَّمَا الْأَعْمَالُ بِالنِّيَّاتِ',
      ]);
    });

    test('kategori tidak dikenal ditolak', () {
      final j = _fixture()..['kategori'] = 'tidak-ada';
      expect(
        () => imporKitab(sqlite3.openInMemory(), _kategori(), [
          KitabData.fromJson(j, asal: 'uji'),
        ]),
        throwsA(
          isA<DataKitabTidakValid>().having(
            (e) => e.pesan,
            'pesan',
            contains('tidak-ada'),
          ),
        ),
      );
    });

    test('id kitab ganda ditolak', () {
      final k = KitabData.fromJson(_fixture(), asal: 'uji');
      expect(
        () => imporKitab(sqlite3.openInMemory(), _kategori(), [k, k]),
        throwsA(isA<DataKitabTidakValid>()),
      );
    });
  });

  group('KitabData.fromJson menolak data tidak lengkap', () {
    for (final kolom in ['id', 'judul_ar', 'penulis_ar', 'sumber', 'lisensi']) {
      test('tanpa "$kolom"', () {
        final j = _fixture()..remove(kolom);
        expect(
          () => KitabData.fromJson(j, asal: 'arbain.json'),
          throwsA(
            isA<DataKitabTidakValid>()
                .having((e) => e.pesan, 'pesan', contains(kolom))
                .having((e) => e.pesan, 'pesan', contains('arbain.json')),
          ),
        );
      });
    }

    test('id dengan huruf besar/spasi ditolak', () {
      final j = _fixture()..['id'] = 'Kitab Uji';
      expect(
        () => KitabData.fromJson(j, asal: 'uji'),
        throwsA(isA<DataKitabTidakValid>()),
      );
    });

    test('bab kosong ditolak', () {
      final j = _fixture()..['bab'] = [];
      expect(
        () => KitabData.fromJson(j, asal: 'uji'),
        throwsA(isA<DataKitabTidakValid>()),
      );
    });

    test('segmen kosong ditolak', () {
      final j = _fixture()
        ..['bab'] = [
          {
            'judul': 'باب',
            'segmen': ['  '],
          },
        ];
      expect(
        () => KitabData.fromJson(j, asal: 'uji'),
        throwsA(isA<DataKitabTidakValid>()),
      );
    });
  });

  test('bangunDatabaseDariFolder membuat file kitab.db dari folder data', () {
    final tmp = Directory.systemTemp.createTempSync('salaf');
    addTearDown(() => tmp.deleteSync(recursive: true));
    File('data/kategori.json').copySync('${tmp.path}/kategori.json');
    Directory('${tmp.path}/kitab').createSync();
    File('test/fixtures/kitab_uji.json').copySync('${tmp.path}/kitab/uji.json');
    final out = File('${tmp.path}/hasil/kitab.db');

    final ringkasan = bangunDatabaseDariFolder(tmp, out);

    expect(out.existsSync(), isTrue);
    expect(ringkasan.jumlahKitab, 1);
    expect(ringkasan.jumlahSegmen, 3);
    final db = sqlite3.open(out.path);
    addTearDown(db.close);
    expect(
      db.select('PRAGMA user_version').first.values.first,
      versiSkemaKitab,
    );
  });

  test('folder kitab belum ada: tetap berhasil dengan 0 kitab', () {
    final tmp = Directory.systemTemp.createTempSync('salaf');
    addTearDown(() => tmp.deleteSync(recursive: true));
    File('data/kategori.json').copySync('${tmp.path}/kategori.json');

    final r = bangunDatabaseDariFolder(tmp, File('${tmp.path}/kitab.db'));

    expect(r.jumlahKitab, 0);
  });
}
