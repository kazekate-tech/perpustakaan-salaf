import 'package:flutter_test/flutter_test.dart';
import 'package:perpustakaan_salaf/core/arab_normal.dart';

void main() {
  group('normalisasiArab', () {
    test('menghapus harakat, tanwin, sukun, syaddah', () {
      expect(
        normalisasiArab('إِنَّمَا الْأَعْمَالُ بِالنِّيَّاتِ'),
        'انما الاعمال بالنيات',
      );
    });

    test('dengan dan tanpa harakat menghasilkan teks yang sama', () {
      expect(
        normalisasiArab('بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ'),
        normalisasiArab('بسم الله الرحمن الرحيم'),
      );
    });

    test('menghapus tatwil dan alif khanjariyah', () {
      expect(normalisasiArab('الرحمـــن'), 'الرحمن');
      expect(normalisasiArab('الرَّحْمٰنِ'), 'الرحمن');
    });

    test('menyeragamkan bentuk alif', () {
      expect(normalisasiArab('أ إ آ ٱ ا'), 'ا ا ا ا ا');
    });

    test('menyeragamkan ya, ta marbuthah, hamzah di atas wawu/ya', () {
      expect(normalisasiArab('على'), 'علي');
      expect(normalisasiArab('الصلاة'), 'الصلاه');
      expect(normalisasiArab('مؤمن'), 'مومن');
      expect(normalisasiArab('مسائل'), 'مسايل');
    });

    test('menyeragamkan huruf Persia yang mirip', () {
      expect(normalisasiArab('کتاب علی'), 'كتاب علي');
    });

    test('menghapus tanda waqaf Al-Quran', () {
      expect(normalisasiArab('الحمد لله ۚ رب'), 'الحمد لله رب');
    });

    test('merapikan spasi dan baris baru', () {
      expect(normalisasiArab('  قال \n\t رسول   الله  '), 'قال رسول الله');
    });

    test('teks kosong atau tanpa huruf Arab tetap aman', () {
      expect(normalisasiArab(''), '');
      expect(normalisasiArab('   '), '');
      expect(normalisasiArab('Hadits 1'), 'Hadits 1');
    });
  });
}
