import 'package:flutter_test/flutter_test.dart';

import '../../tools/src/wikisource.dart';

void main() {
  group('buangBaris', ujiBuangBaris);

  group('uraiWikitext', () {
    test('judul bagian (=== ... ===) memulai bab baru; teks sebelumnya jadi bab pembuka', () {
      const wiki = '''
{{تصفحية
| الأصول الثلاثة
| }}
{{بسملة}}

اعلم رحمك الله.

===الأصل الأول===
فإذا قيل لك: من ربك؟

=== الأصل الثاني ===
معرفة دين الإسلام.
''';
      final h = uraiWikitext(wiki, judulPembuka: 'مقدمة');
      expect(h.bab.map((b) => b.judul), [
        'مقدمة',
        'الأصل الأول',
        'الأصل الثاني',
      ]);
      expect(h.bab[0].segmen, ['بسم الله الرحمن الرحيم', 'اعلم رحمك الله.']);
      expect(h.bab[1].segmen, ['فإذا قيل لك: من ربك؟']);
    });

    test('template dikenal diganti teksnya', () {
      final h = uraiWikitext(
        'قال رسول الله {{صل}} وقال الشافعي {{رحمه الله تعالى}}: نعم',
        judulPembuka: 'م',
      );
      expect(
        h.bab.single.segmen.single,
        'قال رسول الله ﷺ وقال الشافعي رحمه الله تعالى: نعم',
      );
    });

    test('catatan kaki <ref> dibuang', () {
      final h = uraiWikitext(
        'والدليل {وَالْعَصْرِ}. <ref>سورة العصر</ref> فبدأ <ref name="a"/>بالعلم',
        judulPembuka: 'م',
      );
      expect(h.bab.single.segmen.single, 'والدليل {وَالْعَصْرِ}. فبدأ بالعلم');
    });

    test('tautan wiki jadi teks biasa, kategori dibuang', () {
      final h = uraiWikitext(
        'قال [[الشافعي]] و[[صحيح البخاري|البخاري]]\n[[تصنيف:كتب]]',
        judulPembuka: 'م',
      );
      expect(h.bab.single.segmen, ['قال الشافعي والبخاري']);
    });

    test('huruf tebal/miring, tag HTML, dan kata ajaib dibuang', () {
      final h = uraiWikitext(
        "__لاتحريرقسم__\n'''الأولى''': ''العلم''.\n</div>",
        judulPembuka: 'م',
      );
      expect(h.bab.single.segmen, ['الأولى: العلم.']);
    });

    test('setiap baris tidak kosong jadi satu segmen; spasi dirapikan', () {
      final h = uraiWikitext(
        'السطر  الأول\nالسطر الثاني\n\n\n  السطر الثالث  ',
        judulPembuka: 'م',
      );
      expect(h.bab.single.segmen, [
        'السطر الأول',
        'السطر الثاني',
        'السطر الثالث',
      ]);
    });

    test('template tak dikenal dibuang dan dilaporkan sebagai peringatan', () {
      final h = uraiWikitext(
        'نص {{قالب غريب|س}} آخر\n{{هامش2}}',
        judulPembuka: 'م',
      );
      expect(h.bab.single.segmen, ['نص آخر']);
      expect(h.peringatan, contains(contains('قالب غريب')));
    });

    test('bagian yang judulnya cocok polaBuang dilewati sampai judul setingkat berikutnya', () {
      const wiki = '''
=== الحديث الأول ===
إنما الأعمال بالنيات
====شرح وفوائد الحديث====
شرح طويل
=== الحديث الثاني ===
بينما نحن جلوس
''';
      final h = uraiWikitext(wiki, judulPembuka: 'م', polaBuang: RegExp('شرح'));
      expect(h.bab.map((b) => b.judul), ['الحديث الأول', 'الحديث الثاني']);
      expect(h.bab[0].segmen, ['إنما الأعمال بالنيات']);
    });

    test('bab pembuka kosong tidak ikut', () {
      final h = uraiWikitext(
        '{{رأسية|عنوان=س}}\n=== باب ===\nنص',
        judulPembuka: 'م',
      );
      expect(h.bab.map((b) => b.judul), ['باب']);
    });
  });
}

void ujiBuangBaris() {
  test('buangBaris membuang baris yang awalnya cocok', () {
    expect(buangBaris('a1\nb2\nc3\nd4', {2: 'b', 4: 'd'}), 'a1\nc3');
  });

  test(
    'buangBaris menolak bila awal teks tidak cocok atau baris tidak ada',
    () {
      expect(() => buangBaris('a1\nb2', {2: 'x'}), throwsArgumentError);
      expect(() => buangBaris('a1\nb2', {5: 'a'}), throwsArgumentError);
    },
  );
}
