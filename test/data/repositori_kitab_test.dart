import 'package:flutter_test/flutter_test.dart';
import 'package:perpustakaan_salaf/data/repositori_kitab.dart';

import '../bantuan_uji.dart';

void main() {
  test('segmen: teks satu paragraf, null bila tidak ada', () {
    final repo = RepositoriKitab(databaseUji());
    expect(repo.segmen('kitab-uji', 3)!.teks, 'الصلاة عماد الدين');
    expect(repo.segmen('kitab-uji', 99), isNull);
    expect(repo.segmen('tidak-ada', 1), isNull);
  });

  group('pencarian', ujiPencarian);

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

  group('nomor bab yang ditampilkan', () {
    List<int?> nomor(List<String> judul) => nomorTampilBab([
      for (final (i, j) in judul.indexed)
        Bab(id: i, urutan: i + 1, judul: j, jumlahSegmen: 1),
    ]);

    test('judul tanpa nomor: nomor urut', () {
      expect(nomor(['مقدمة المؤلف', 'الباب الأول', 'الباب الثاني (1)']), [
        1,
        2,
        3,
      ]);
    });

    test('judul bernomor: ikut nomor di judul, mukadimah tanpa nomor', () {
      expect(
        nomor([
          'مقدمة المؤلف',
          '1 - باب الإخلاص',
          'كتاب الأدب • 84 - باب الحياء',
        ]),
        [null, 1, 84],
      );
    });

    test('tidak ada bab', () => expect(nomor([]), isEmpty));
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

void ujiPencarian() {
  late RepositoriKitab repo;
  setUp(() => repo = RepositoriKitab(databaseUji()));

  test('cari: tanpa harakat menemukan teks berharakat', () {
    final h = repo.cari('الاعمال');
    expect(h.hasil.single.nomor, 2);
    expect(h.hasil.single.teks, 'إِنَّمَا الْأَعْمَالُ بِالنِّيَّاتِ');
    expect(h.hasil.single.babJudul, 'الباب الأول');
    expect(h.hasil.single.kitab.id, 'kitab-uji');
    expect(h.kata, ['الاعمال']);
    expect(h.terpotong, isFalse);
  });

  test('cari: harakat di kata kunci diabaikan, hamzah diseragamkan', () {
    expect(repo.cari('الأَعْمَالُ').hasil.single.nomor, 2);
    expect(repo.cari('الصَّلَاة').hasil.single.nomor, 3);
  });

  test('cari: potongan kata', () {
    expect(repo.cari('نيات').hasil.single.nomor, 2);
  });

  test('cari: beberapa kata harus ada semua, urutan bebas', () {
    expect(repo.cari('الدين الصلاة').hasil.single.nomor, 3);
    expect(repo.cari('الدين الاعمال').hasil, isEmpty);
  });

  test('cari: kata pendek ikut menyaring', () {
    expect(repo.cari('الصلاة عم').hasil, hasLength(1));
    expect(repo.cari('الصلاة زز').hasil, isEmpty);
  });

  test('cari: kurang dari 3 huruf → kosong, terlaluPendek', () {
    for (final k in ['', '  ', 'ال', 'بِسْ']) {
      final h = repo.cari(k);
      expect(h.terlaluPendek, isTrue, reason: k);
      expect(h.hasil, isEmpty);
    }
  });

  test('cari: tanda kutip & simbol tidak membuat error', () {
    expect(repo.cari('"الله'), isA<HasilPencarian>());
    expect(repo.cari('الله" OR "x').hasil, isEmpty);
    expect(repo.cari('*** NEAR( )').hasil, isEmpty);
  });

  test('cari: batas jumlah hasil', () {
    final h = repo.cari('ال', batas: 1);
    expect(h.terlaluPendek, isTrue);
    final h2 = repo.cari('الله الرحمن', batas: 0);
    expect(h2.hasil, isEmpty);
    expect(h2.terpotong, isTrue);
  });
}
