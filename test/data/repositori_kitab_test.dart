import 'package:flutter_test/flutter_test.dart';
import 'package:perpustakaan_salaf/data/repositori_kitab.dart';

import '../bantuan_uji.dart';

void main() {
  late RepositoriKitab repo;
  setUp(() => repo = RepositoriKitab(databaseUji()));

  test('daftarKategori: 6 kategori urut, dengan jumlah kitab', () {
    final k = repo.daftarKategori();
    expect(k.map((e) => e.slug), [
      'aqidah',
      'hadits',
      'fiqih',
      'adab',
      'tafsir',
      'sirah',
    ]);
    expect(k[1].namaId, 'Hadits');
    expect(k[1].namaAr, 'الحديث');
    expect(k[1].jumlahKitab, 1);
    expect(k[0].jumlahKitab, 0);
  });

  test('kitabDalamKategori', () {
    final daftar = repo.kitabDalamKategori('hadits');
    expect(daftar.single.id, 'kitab-uji');
    expect(daftar.single.judulAr, 'كتاب الاختبار');
    expect(daftar.single.penulisId, 'Penulis Uji');
    expect(daftar.single.wafatH, 676);
    expect(repo.kitabDalamKategori('fiqih'), isEmpty);
  });

  test('kitab: detail satu kitab, null bila tidak ada', () {
    expect(repo.kitab('kitab-uji')!.sumber, 'Data uji buatan sendiri');
    expect(repo.kitab('tidak-ada'), isNull);
  });

  test('daftarBab: urut, dengan jumlah segmen', () {
    final bab = repo.daftarBab('kitab-uji');
    expect(bab.map((b) => b.judul), ['الباب الأول', 'الباب الثاني']);
    expect(bab.map((b) => b.jumlahSegmen), [2, 1]);
    expect(bab.map((b) => b.urutan), [1, 2]);
    expect(repo.daftarBab('tidak-ada'), isEmpty);
  });

  test('teks wafat', () {
    expect(teksWafat(676, 1277), 'w. 676 H / 1277 M');
    expect(teksWafat(676, null), 'w. 676 H');
    expect(teksWafat(null, 1277), 'w. 1277 M');
    expect(teksWafat(null, null), '');
  });
}
