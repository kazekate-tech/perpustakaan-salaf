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

  test('segmenBab: teks asli urut dengan nomor', () {
    final bab = repo.daftarBab('kitab-uji');
    final s1 = repo.segmenBab(bab[0].id);
    expect(s1.map((s) => s.nomor), [1, 2]);
    expect(s1[1].teks, 'إِنَّمَا الْأَعْمَالُ بِالنِّيَّاتِ');
    expect(repo.segmenBab(bab[1].id).single.nomor, 3);
    expect(repo.segmenBab(9999), isEmpty);
  });

  test('babDenganNomor: bab yang memuat segmen bernomor itu', () {
    expect(repo.babDenganNomor('kitab-uji', 1)!.urutan, 1);
    expect(repo.babDenganNomor('kitab-uji', 3)!.urutan, 2);
    expect(repo.babDenganNomor('kitab-uji', 99), isNull);
    expect(repo.babDenganNomor('tidak-ada', 1), isNull);
  });
}
