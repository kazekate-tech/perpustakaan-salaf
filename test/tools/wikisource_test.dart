import 'package:flutter_test/flutter_test.dart';

import '../../tools/src/wikisource.dart';

void main() {
  group('judul kosong', ujiJudulKosong);
  group('template baru', ujiTemplateBaru);
  group('buangBaris', ujiBuangBaris);
  group('kitab banyak halaman', ujiBanyakHalaman);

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

void ujiTemplateBaru() {
  test('{{ص}} menjadi ﷺ', () {
    final h = uraiWikitext('قال {{ص}} كذا', judulPembuka: 'م');
    expect(h.bab.single.segmen.single, 'قال ﷺ كذا');
    expect(h.peringatan, isEmpty);
  });

  test('{{قرآن}} dengan teks → ﴿teks﴾', () {
    final h = uraiWikitext(
      'قال تعالى: {{قرآن|س=4|آ=48|إِنَّ اللَّهَ لَا يَغْفِرُ }} وقال',
      judulPembuka: 'م',
    );
    expect(
      h.bab.single.segmen.single,
      'قال تعالى: ﴿إِنَّ اللَّهَ لَا يَغْفِرُ﴾ وقال',
    );
  });

  test('{{قرآن}} hanya nomor: pakai isiTemplate, tanpa itu → peringatan', () {
    const wiki = 'الدليل: {{قرآن|32|22}}';
    final tanpa = uraiWikitext(wiki, judulPembuka: 'م');
    expect(tanpa.peringatan, hasLength(1));
    final dengan = uraiWikitext(
      wiki,
      judulPembuka: 'م',
      isiTemplate: {'قرآن|32|22': '﴿ومن أظلم﴾'},
    );
    expect(dengan.bab.single.segmen.single, 'الدليل: ﴿ومن أظلم﴾');
    expect(dengan.peringatan, isEmpty);
  });

  test('entitas HTML diubah menjadi huruf', () {
    final h = uraiWikitext('أ&nbsp;&#91;ب&#93; &#x41;', judulPembuka: 'م');
    expect(h.bab.single.segmen.single, 'أ [ب] A');
  });
}

void ujiJudulKosong() {
  test('judul tanpa isi digabung dengan judul berikutnya', () {
    final h = uraiWikitext(
      'pembuka\n== أ ==\n=== ب ===\nisi1\n== ج ==\nisi2',
      judulPembuka: 'م',
    );
    expect(h.bab.map((b) => b.judul), ['م', 'أ • ب', 'ج']);
  });

  test('pembuka kosong tetap diganti judul pertama (tidak digabung)', () {
    final h = uraiWikitext('== أ ==\nisi', judulPembuka: 'م');
    expect(h.bab.single.judul, 'أ');
  });
}

void ujiBanyakHalaman() {
  test('{{صلى}}, {{صلل}}, {{صل.}} → ﷺ', () {
    final h = uraiWikitext('أ {{صلى}} ب {{صلل}} ج {{صل.}}', judulPembuka: 'م');
    expect(h.bab.single.segmen.single, 'أ ﷺ ب ﷺ ج ﷺ');
    expect(h.peringatan, isEmpty);
  });

  test('{{أبيات}}: satu bait per paragraf, dua shathr dipisah *', () {
    final h = uraiWikitext(
      'قبل\n{{أبيات|\nشطر1\\\\شطر2\nشطر3\\\\شطر4}}\nبعد',
      judulPembuka: 'م',
    );
    expect(h.bab.single.segmen, ['قبل', 'شطر1 * شطر2', 'شطر3 * شطر4', 'بعد']);
  });

  test('levelBab: sub-judul jadi paragraf biasa', () {
    final h = uraiWikitext(
      '== الباب ==\nisi1\n=== فصل ===\nisi2',
      judulPembuka: 'م',
      levelBab: 2,
    );
    expect(h.bab.single.judul, 'الباب');
    expect(h.bab.single.segmen, ['isi1', 'فصل', 'isi2']);
  });

  test('judul "==X===" (tidak seimbang) tanpa sisa "="', () {
    final h = uraiWikitext('==الباب===\nisi', judulPembuka: 'م', levelBab: 2);
    expect(h.bab.single.judul, 'الباب');
  });

  test('template navigasi & SUBPAGENAME dibuang tanpa peringatan', () {
    final h = uraiWikitext(
      'isi\n{{إغاثة اللهفان}}\n[[تصنيف:إغاثة اللهفان|{{SUBPAGENAME}}]]',
      judulPembuka: 'م',
    );
    expect(h.bab.single.segmen, ['isi']);
    expect(h.peringatan, isEmpty);
  });
}
