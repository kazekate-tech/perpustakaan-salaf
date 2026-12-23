// Memeriksa semua kitab sungguhan di folder data/ (bukan data uji).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:perpustakaan_salaf/core/arab_normal.dart';
import 'package:perpustakaan_salaf/data/impor_kitab.dart';
import 'package:perpustakaan_salaf/data/repositori_kitab.dart';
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

  test('penanda kata: peta polos cocok dengan teks_polos di database', () {
    for (final r in db.select('SELECT teks_asli, teks_polos FROM segmen')) {
      expect(petakanPolos(r['teks_asli'] as String).polos, r['teks_polos']);
    }
  });

  test('pencarian aplikasi di kitab nyata: harakat tidak berpengaruh', () {
    final repo = RepositoriKitab(db);
    final polos = repo.cari('الطاغوت');
    expect(polos.hasil, isNotEmpty);
    expect(repo.cari('الطَّاغُوتِ').hasil.length, polos.hasil.length);
    for (final h in polos.hasil) {
      expect(cariRentang(h.teks, polos.kata), isNotEmpty, reason: h.teks);
    }
  });

  test('Al-Arba\'in: 42 hadits, tanpa syarah', () {
    final bab = db.select(
      "SELECT judul FROM bab WHERE kitab_id = 'arbain-nawawiyah' ORDER BY urutan",
    );
    expect(bab, hasLength(42));
    expect(bab.first['judul'], 'الحديث الأول');
    expect(bab.last['judul'], 'الحديث الثاني والأربعون');
    expect(
      db.select(
        "SELECT 1 FROM segmen WHERE kitab_id = 'arbain-nawawiyah' "
        "AND teks_polos LIKE '%قوله ﷺ%'",
      ),
      isEmpty,
      reason: 'kalimat khas syarah tidak boleh ikut',
    );
  });

  test('Kitab At-Tauhid: paragraf pembuka tidak lagi dobel', () {
    final n = db
        .select(
          "SELECT COUNT(*) n FROM segmen WHERE kitab_id = 'kitab-tauhid' "
          "AND teks_polos LIKE 'وعن معاذ بن جبل رضي الله عنه قال: كنت رديف%'",
        )
        .first['n'];
    expect(n, 1);
    final judul = db.select(
      "SELECT judul FROM bab WHERE kitab_id = 'kitab-tauhid' ORDER BY urutan",
    );
    expect(judul, hasLength(66));
    expect(judul.first['judul'], 'كتاب التوحيد');
  });

  test('kitab berjudul bab nomor: hanya mukadimah yang tanpa nomor', () {
    final repo = RepositoriKitab(db);
    for (final k in repo.semuaKitab()) {
      expect(
        nomorTampilBab(repo.daftarBab(k.id)).skip(1),
        isNot(contains(null)),
        reason: k.id,
      );
    }
  });

  test('13 kitab, tidak ada sisa format wiki di teks', () {
    expect(db.select('SELECT COUNT(*) n FROM kitab').first['n'], 13);
    final sisa = db.select(
      "SELECT kitab_id, nomor FROM segmen WHERE teks_asli LIKE '%{{%' "
      "OR teks_asli LIKE '%[[%' OR teks_asli LIKE '%&nbsp;%' "
      "OR teks_asli LIKE '%<ref%' OR teks_asli LIKE '%''''%'",
    );
    expect(sisa, isEmpty, reason: '$sisa');
  });

  test(
    'Ighatsatul Lahfan: 48 bab berurutan dari mukadimah sampai bab 13 (34)',
    () {
      final bab = db
          .select(
            "SELECT judul FROM bab WHERE kitab_id = 'ighatsatul-lahfan' ORDER BY urutan",
          )
          .map((r) => r['judul'] as String)
          .toList();
      expect(bab, hasLength(48));
      expect(bab.first, 'مقدمة المؤلف');
      expect(bab[1], startsWith('الباب الأول'));
      expect(bab.last, 'الباب الثالث عشر (34)');
      expect(bab.where((j) => j.contains('=')), isEmpty);
    },
  );

  test('Nawaqidhul Islam: 10 pembatal, ayat tampil dalam ﴿ ﴾', () {
    final bab = db.select(
      "SELECT judul FROM bab WHERE kitab_id = 'nawaqidh-islam' ORDER BY urutan",
    );
    expect(bab, hasLength(11)); // pembuka + 10 pembatal
    final ayat =
        db
                .select(
                  "SELECT COUNT(*) n FROM segmen WHERE kitab_id = 'nawaqidh-islam' "
                  "AND teks_asli LIKE '%﴿%﴾%'",
                )
                .first['n']
            as int;
    expect(ayat, greaterThanOrEqualTo(5));
  });

  List<String> kolom(String kitabId, String tabel, String kolom, String urut) =>
      db
          .select(
            'SELECT $kolom FROM $tabel WHERE kitab_id = ? ORDER BY $urut',
            [kitabId],
          )
          .map((r) => r[kolom] as String)
          .toList();
  int? nomorDi(String teks, RegExp pola) {
    final m = pola.firstMatch(teks);
    return m == null ? null : int.parse(m.group(1)!);
  }

  for (final (id, jumlahHadits) in [
    ('riyadhus-shalihin', 1896),
    ('umdatul-ahkam', 430),
  ]) {
    group('Dari OpenITI: $id', () {
      List<String> judul() => kolom(id, 'bab', 'judul', 'urutan');
      List<String> segmen() => kolom(id, 'segmen', 'teks_asli', 'nomor');

      test('hadits 1 sampai $jumlahHadits lengkap dan berurutan', () {
        final nomor = segmen()
            .map((t) => nomorDi(t, RegExp(r'^(\d+) - ')))
            .whereType<int>()
            .toList();
        expect(nomor, List.generate(jumlahHadits, (i) => i + 1));
      });

      test('tidak ada sisa penanda OpenITI', () {
        final sisa = judul()
            .followedBy(segmen())
            .where((t) => RegExp(r'[A-Za-z#~{}<>|%?]').hasMatch(t));
        expect(sisa, isEmpty);
      });

      // Di teks digital, satu tanda hubung sering dipakai bersama oleh sisipan
      // dan doa singkat: «- بضم الخاء - رضي الله عنه -».
      test('tanda hubung penutup sisipan tidak ikut terbuang', () {
        final pincang = RegExp(
          r'--|^- |- (?:بكسر|بفتح|بضم|وأبوه)[^-«»]*رضي الله|'
          r'- يعني:? النبي ﷺ [\u0621-\u064A]',
        );
        expect(segmen().where(pincang.hasMatch), isEmpty);
      });

      test('setiap perbaikan yang tercatat punya alasan dan sudah dipakai', () {
        final meta = jsonDecode(
          File('data/sumber/$id.meta.json').readAsStringSync(),
        ) as Map<String, dynamic>;
        final koreksi = ((meta['_konversi'] as Map)['koreksi'] as List)
            .cast<Map<String, dynamic>>();
        expect(koreksi, isNotEmpty);
        final semua = [...judul(), ...segmen()].join('\n');
        for (final k in koreksi) {
          expect(k['alasan'], isNotEmpty, reason: '${k['cari']}');
          expect(semua, contains(k['ganti']));
        }
      });
    });
  }

  test('Riyadhus Shalihin: mukadimah, lalu bab 1 sampai 372 berurutan', () {
    final judul = kolom('riyadhus-shalihin', 'bab', 'judul', 'urutan');
    expect(judul.first, 'مقدمة المؤلف الإمام النووي');
    expect(
      judul.skip(1).map((j) => nomorDi(j, RegExp(r'(?:^|• )(\d+) - باب '))),
      List.generate(372, (i) => i + 1),
    );
  });

  test("'Umdatul Ahkam: 82 bab, dari mukadimah sampai bab terakhir", () {
    final judul = kolom('umdatul-ahkam', 'bab', 'judul', 'urutan');
    expect(judul, hasLength(82));
    expect(judul.take(3), [
      'مقدمة المؤلف',
      'كتاب الطهارة',
      'باب دخول الخلاء والاستطابة',
    ]);
    expect(judul.last, 'باب بيع المدبر');
  });

  test("'Umdatul Ahkam: hanya matan, tanpa tulisan penyunting modern", () {
    final segmen = kolom('umdatul-ahkam', 'segmen', 'teks_asli', 'nomor');
    final penyunting = RegExp(
      r'السمسار هو متولي البيع|هي المعاملة على الأرض ببعض|أن تضع المرأة ولدها|'
      r'قال المصنف|"|(?<![\u0621-\u064A])أه(?![\u0621-\u064A])',
    );
    expect(segmen.where(penyunting.hasMatch), isEmpty);
  });

  test('hadits niat ketemu lewat pencarian di tiga kitab hadits', () {
    final h = RepositoriKitab(db).cari('إنما الأعمال بالنيات');
    expect(
      h.hasil.map((e) => e.kitab.id),
      containsAll(['arbain-nawawiyah', 'riyadhus-shalihin', 'umdatul-ahkam']),
    );
  });

  test('pencarian lintas kitab: التوحيد ada di banyak kitab', () {
    final kitab = RepositoriKitab(db)
        .cari('التوحيد', batas: 5000)
        .hasil
        .map((e) => e.kitab.id)
        .toSet();
    expect(kitab.length, greaterThanOrEqualTo(3));
  });
}
