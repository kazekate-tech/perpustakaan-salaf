import 'package:flutter_test/flutter_test.dart';
import 'package:perpustakaan_salaf/core/arab_normal.dart';

String potong(String teks, Rentang r) => teks.substring(r.awal, r.akhir);

void main() {
  group('petakanPolos', () {
    for (final contoh in [
      'إِنَّمَا الْأَعْمَالُ بِالنِّيَّاتِ',
      '  بِسْمِ   اللَّهِ\nالرَّحْمَنِ  ',
      'مُؤْمِنٌ عَلَى الصَّلَاةِ ـــ',
      '',
      'ﷺ (قال) «نعم»',
    ]) {
      test('polos sama dengan normalisasiArab: "$contoh"', () {
        final p = petakanPolos(contoh);
        expect(p.polos, normalisasiArab(contoh));
        expect(p.asal.length, p.polos.length);
      });
    }
  });

  group('cariRentang', () {
    const teks = 'إِنَّمَا الْأَعْمَالُ بِالنِّيَّاتِ';

    test('kata tanpa harakat ditemukan di teks berharakat', () {
      final r = cariRentang(teks, ['الاعمال']);
      expect(r, hasLength(1));
      expect(potong(teks, r.single), 'الْأَعْمَالُ');
    });

    test('potongan kata, harakat penutup ikut ditandai', () {
      final r = cariRentang(teks, ['نيات']);
      expect(potong(teks, r.single), 'نِّيَّاتِ');
    });

    test('beberapa kata, urut', () {
      final r = cariRentang(teks, ['نيات', 'انما']);
      expect(r.map((e) => potong(teks, e)), ['إِنَّمَا', 'نِّيَّاتِ']);
    });

    test('muncul berkali-kali', () {
      const t = 'الله أكبر الله أكبر';
      expect(cariRentang(t, ['الله']), hasLength(2));
      expect(cariRentang(t, ['اكبر']).map((e) => potong(t, e)), [
        'أكبر',
        'أكبر',
      ]);
    });

    test('kata yang tumpang-tindih digabung', () {
      const t = 'الرحمن';
      expect(cariRentang(t, ['الرح', 'حمن']), [const Rentang(0, 6)]);
    });

    test('frasa melewati spasi ganda', () {
      const t = 'بسم   الله';
      expect(potong(t, cariRentang(t, ['بسم الله']).single), t);
    });

    test('tidak ditemukan / kata kosong', () {
      expect(cariRentang(teks, ['صلاه']), isEmpty);
      expect(cariRentang(teks, ['']), isEmpty);
    });
  });

  group('buatCuplikan', () {
    test('teks pendek tidak dipotong', () {
      const t = 'إِنَّمَا الْأَعْمَالُ بِالنِّيَّاتِ';
      final r = cariRentang(t, ['نيات']);
      final c = buatCuplikan(t, r);
      expect(c.teks, t);
      expect(c.rentang, r);
    });

    test('teks panjang dipotong di sekitar kata, rentang tetap tepat', () {
      final t =
          '${List.filled(40, 'كلمة').join(' ')} الطاغوت '
          '${List.filled(60, 'اخرى').join(' ')}';
      final c = buatCuplikan(
        t,
        cariRentang(t, ['طاغوت']),
        sebelum: 30,
        sesudah: 40,
      );
      expect(c.teks.startsWith('… '), isTrue);
      expect(c.teks.endsWith(' …'), isTrue);
      expect(c.teks.length, lessThan(t.length));
      expect(
        c.teks.substring(c.rentang.single.awal, c.rentang.single.akhir),
        'طاغوت',
      );
      // Tidak memotong di tengah kata.
      expect(c.teks.substring(2).split(' ').first, 'كلمة');
    });

    test('kata di awal teks: tanpa "…" di depan', () {
      final t = 'الطاغوت ${List.filled(80, 'اخرى').join(' ')}';
      final c = buatCuplikan(
        t,
        cariRentang(t, ['الطاغوت']),
        sebelum: 30,
        sesudah: 40,
      );
      expect(c.teks.startsWith('الطاغوت'), isTrue);
      expect(c.rentang.single, const Rentang(0, 7));
    });
  });
}
