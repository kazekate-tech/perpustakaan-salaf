// Memeriksa semua kitab sungguhan di folder data/ (bukan data uji).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:perpustakaan_salaf/core/arab_normal.dart';
import 'package:perpustakaan_salaf/data/impor_kitab.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  late Directory tmp;
  late Database db;

  setUpAll(() {
    tmp = Directory.systemTemp.createTempSync('salaf');
    final out = File('${tmp.path}/kitab.db');
    bangunDatabaseDariFolder(Directory('data'), out);
    db = sqlite3.open(out.path);
  });

  tearDownAll(() {
    db.close();
    tmp.deleteSync(recursive: true);
  });

  int jumlahHasil(String kataKunci) =>
      db.select('SELECT COUNT(*) n FROM segmen_fts WHERE segmen_fts MATCH ?', [
            '"${normalisasiArab(kataKunci)}"',
          ]).first['n']
          as int;

  test('setiap kitab punya sumber dan lisensi yang tercatat di SUMBER.md', () {
    final sumberMd = File('data/SUMBER.md').readAsStringSync();
    for (final r in db.select('SELECT id, sumber, lisensi FROM kitab')) {
      expect(
        sumberMd,
        contains('`${r['id']}`'),
        reason: 'Kitab ${r['id']} belum dicatat di data/SUMBER.md',
      );
    }
  });

  test('Al-Ushul Ats-Tsalatsah: 4 bab, judul sesuai', () {
    final bab = db
        .select(
          "SELECT judul FROM bab WHERE kitab_id = 'ushul-tsalatsah' ORDER BY urutan",
        )
        .map((r) => r['judul'])
        .toList();
    expect(bab, ['مقدمة', 'الأصل الأول', 'الأصل الثاني', 'الأصل الثالث']);
  });

  test('pencarian di kitab nyata: dengan & tanpa harakat sama hasilnya', () {
    final polos = jumlahHasil('الطاغوت');
    expect(polos, greaterThan(0));
    expect(jumlahHasil('الطَّاغُوتِ'), polos);
  });
}
