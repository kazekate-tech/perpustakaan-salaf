// Potongan contoh diambil dari berkas OpenITI «رياض الصالحين»
// (0676Nawawi.RiyadSalihin.Shamela0002348-ara5) dan «عمدة الأحكام»
// (0600CabdGhaniMaqdisi.CumdatAhkam.Shamela0006075-ara1), bukan diketik dari
// ingatan.
import 'package:flutter_test/flutter_test.dart';

import '../../tools/src/openiti.dart';
import '../../tools/src/wikisource.dart' show HasilUrai;

const _kepala =
    '######OpenITI#\n\n#META# 020.BookTITLE\t:: رياض الصالحين\n'
    '#META#Header#End#\n\n';

HasilUrai _urai(
  String isi, {
  Set<int> judulLanjutan = const {},
  Map<String, String> ejaan = const {},
  List<Koreksi> koreksi = const [],
  Map<int, String> buangBaris = const {},
}) => uraiOpenIti(
  '$_kepala# PageV00P000\n### | مقدمة\n$isi',
  mulai: 'مقدمة',
  judulLanjutan: judulLanjutan,
  ejaan: ejaan,
  koreksi: koreksi,
  buangBaris: buangBaris,
);

/// Nomor baris pertama dari `isi` di dalam [_urai].
const _barisIsi = 8;

void main() {
  test('teks penyunting sebelum judul «mulai» tidak ikut', () {
    final h = uraiOpenIti(
      '$_kepala# PageV00P000\n### | [رياض الصالحين]\n# هذا وبالله التوفيق.\n'
      '### | مقدمة المؤلف\n# الحمد لله.\n',
      mulai: 'مقدمة المؤلف',
    );
    expect(h.bab.single.judul, 'مقدمة المؤلف');
    expect(h.bab.single.segmen, ['الحمد لله.']);
  });

  test('judul «mulai» harus ada tepat satu kali', () {
    expect(
      () => uraiOpenIti('$_kepala### | باب\n# نص.\n', mulai: 'مقدمة'),
      throwsArgumentError,
    );
  });

  test('baris ~~ disambung; penanda halaman & ms dibuang', () {
    final h = _urai(
      '# نعمة العباد وأصوب طريق له في\n~~ذلك، ms006 وأرشد ما يسلكه. PageV01P005\n',
    );
    expect(h.bab.single.segmen, [
      'نعمة العباد وأصوب طريق له في ذلك، وأرشد ما يسلكه.',
    ]);
  });

  test('«### \$ n - باب» = bab baru; nomor hadits menempel di paragrafnya', () {
    final h = _urai(
      '# الحمد لله.\n'
      '### \$ 1 - باب الإخلاص والأحوال البارزة ms006 والخفية (1)\n'
      '# قال الله تعالى.\n# PageV01P009\n'
      '### | 1 - \n# وعن أمير المؤمنين. PageV00P000\n# ومعناه: لا هجرة.\n'
      '### | 209 ms075 - \n# وعن أبي حميد.\n',
    );
    expect(h.bab.map((b) => b.judul), [
      'مقدمة',
      '1 - باب الإخلاص والأحوال البارزة والخفية',
    ]);
    expect(h.bab[1].segmen, [
      'قال الله تعالى.',
      '1 - وعن أمير المؤمنين.',
      'ومعناه: لا هجرة.',
      '209 - وعن أبي حميد.',
    ]);
  });

  test('judul «كتاب» tanpa isi digabung dengan bab berikutnya', () {
    final h = _urai(
      '# الحمد لله.\n### | (1) - كتاب الأدب\n### \$ 84 - باب الحياء\n# نص.\n'
      '### \$ 19 - كتاب الاستغفار\n### \$ 371 - باب الأمر\n# نص.\n',
    );
    expect(h.bab.map((b) => b.judul), [
      'مقدمة',
      'كتاب الأدب • 84 - باب الحياء',
      'كتاب الاستغفار • 371 - باب الأمر',
    ]);
  });

  test('judul yang terpotong disambung bila nomornya terdaftar', () {
    const isi =
        '# الحمد لله.\n### \$ 239 - باب فضل العبادة في الهرج\n'
        '# وهو: الاختلاط والفتن ونحوها\n### | 1366 - \n# عن معقل.\n';
    expect(_urai(isi).bab[1].segmen, hasLength(2));
    final h = _urai(isi, judulLanjutan: {239});
    expect(
      h.bab[1].judul,
      '239 - باب فضل العبادة في الهرج وهو: الاختلاط والفتن ونحوها',
    );
    expect(h.bab[1].segmen, ['1366 - عن معقل.']);
  });

  test('«### | كتاب …» dan «### | باب …» tanpa nomor = judul bab', () {
    final h = _urai(
      '# الحمد لله.\n### | كتاب الطهارة\n### | 1 - \n# عن عمر بن الخطاب.\n'
      '### | باب السواك \n### | 19 - \n# عن أبي هريرة.\n'
      '### | كتاب الصلاة\n### | باب المواقيت\n### | 50- \n# عن أبي عمرو.\n',
    );
    expect(h.bab.map((b) => b.judul), [
      'مقدمة',
      'كتاب الطهارة',
      'باب السواك',
      'كتاب الصلاة • باب المواقيت',
    ]);
    expect(h.bab.last.segmen, ['50 - عن أبي عمرو.']);
  });

  group('baris yang dibuang (penjelasan penyunting modern)', () {
    const isi =
        '### | 12 - \n# سمعت خليلي يقول: ((حيث يبلغ الوضوء))\n'
        '### | [ص: 32]\n# الحلية: حلية النور التي تبلغ\n~~مابلغ ماء الوضوء.\n'
        '# وفي لفظ لمسلم.\n';

    test('hilang utuh dengan baris sambungannya, dan memutus paragraf', () {
      final h = _urai(isi, buangBaris: {_barisIsi + 3: 'الحلية:'});
      expect(h.bab.single.segmen, [
        '12 - سمعت خليلي يقول: «حيث يبلغ الوضوء»',
        'وفي لفظ لمسلم.',
      ]);
    });

    test('gagal bila awal barisnya tidak cocok', () {
      expect(
        () => _urai(isi, buangBaris: {_barisIsi + 3: 'يدعون:'}),
        throwsArgumentError,
      );
    });

    test('gagal bila nomor itu bukan awal paragraf di dalam kitab', () {
      for (final baris in [6, _barisIsi + 4, 999]) {
        expect(
          () => _urai(isi, buangBaris: {baris: ''}),
          throwsArgumentError,
          reason: 'baris $baris',
        );
      }
    });
  });

  group('halaman terpotong', () {
    test('di tengah kalimat → disambung', () {
      final h = _urai(
        '# قالت: قلت: يا\n### | [ص: 10]\n# رسول الله، كيف يخسف بأولهم؟\n',
      );
      expect(h.bab.single.segmen, [
        'قالت: قلت: يا رسول الله، كيف يخسف بأولهم؟',
      ]);
    });

    test('setelah titik → tetap paragraf baru', () {
      final h = _urai(
        '# متفق عليه.\n### | [ص: 24]\n# وفي رواية لمسلم: «لله أشد فرحا».\n',
      );
      expect(h.bab.single.segmen, [
        'متفق عليه.',
        'وفي رواية لمسلم: «لله أشد فرحا».',
      ]);
    });

    test('setelah titik dua, ayat, atau rujukan → disambung', () {
      final h = _urai(
        '# فقال عمر:\n### | [ص: 1]\n# إنه من حيث علمتم {وبشر الصابرين}\n'
        '### | [ص: 2]\n# [البقرة: 155]، وقال.\n',
      );
      expect(h.bab.single.segmen, [
        'فقال عمر: إنه من حيث علمتم ﴿وبشر الصابرين﴾ [البقرة: 155]، وقال.',
      ]);
    });
  });

  group('paragraf putus', () {
    test('tanpa tanda akhir kalimat → disambung', () {
      final h = _urai('# وصيانة الجوارح وإزالة\n# اعوجاجها، وغير ذلك.\n');
      expect(h.bab.single.segmen, [
        'وصيانة الجوارح وإزالة اعوجاجها، وغير ذلك.',
      ]);
    });

    test('basmalah berdiri sendiri', () {
      final h = _urai('# بسم الله الرحمن الرحيم\n# الحمد لله الواحد القهار.\n');
      expect(h.bab.single.segmen, [
        'بسم الله الرحمن الرحيم',
        'الحمد لله الواحد القهار.',
      ]);
    });

    test('bait syair: dua shathr dipisah « * », tidak disambung', () {
      final h = _urai(
        '# ولقد أحسن القائل (1):\n'
        '# إن لله عبادا فطنا ... طلقوا الدنيا وخافوا الفتنا\n'
        '# نظروا فيها فلما علموا ... أنها ليست لحي وطنا\n'
        '# فإذا كان حالها ما وصفته، فحق على المكلف.\n',
      );
      expect(h.bab.single.segmen, [
        'ولقد أحسن القائل:',
        'إن لله عبادا فطنا * طلقوا الدنيا وخافوا الفتنا',
        'نظروا فيها فلما علموا * أنها ليست لحي وطنا',
        'فإذا كان حالها ما وصفته، فحق على المكلف.',
      ]);
    });
  });

  group('dzikir yang salah ditandai sebagai judul', () {
    test('disambung ke kalimat sebelum dan sesudahnya', () {
      final h = _urai(
        '### | 816 - \n# ثم يقول\n### | : «اللهم باسمك أموت وأحيا» \n'
        '# وإذا استيقظ قال\n### | : «الحمد لله الذي أحيانا». \n'
        '# رواه البخاري. (1) PageV00P000\n',
      );
      expect(h.bab.single.segmen, [
        '816 - ثم يقول: «اللهم باسمك أموت وأحيا» وإذا استيقظ قال: '
            '«الحمد لله الذي أحيانا». رواه البخاري.',
      ]);
    });

    test('kata yang terbelah disatukan lagi', () {
      final h = _urai(
        '# ثم قال: «ا\n### | للهم أسلمت نفسي إليك، ونبيك الذ\n'
        '# ي أرسلت». رواه البخاري.\n',
      );
      expect(h.bab.single.segmen, [
        'ثم قال: «اللهم أسلمت نفسي إليك، ونبيك الذي أرسلت». رواه البخاري.',
      ]);
    });

    test('«و» tunggal menempel ke kata berikutnya', () {
      final h = _urai(
        '# ولا إله إلا الله مثل ذلك، و\n### | لا حول ولا قوة إلا بالله \n'
        '# مثل ذلك». رواه الترمذي.\n',
      );
      expect(h.bab.single.segmen, [
        'ولا إله إلا الله مثل ذلك، ولا حول ولا قوة إلا بالله مثل ذلك». '
            'رواه الترمذي.',
      ]);
    });

    test('kutipan setelah titik dua diberi spasi; judul kosong diabaikan', () {
      final h = _urai(
        '# كان يقول في سجوده:\n### | \n### | «سبوح قدوس». \n'
        '# </span>رواه مسلم.\n',
      );
      expect(h.bab.single.segmen, [
        'كان يقول في سجوده: «سبوح قدوس». رواه مسلم.',
      ]);
    });
  });

  group('perapian teks', () {
    String satu(String s, {Map<String, String> ejaan = const {}}) =>
        _urai('# $s\n', ejaan: ejaan).bab.single.segmen.single;

    test('nomor catatan kaki dibuang, kurung berisi kata tetap', () {
      expect(
        satu('رواه الترمذي، (1) وقال: «حسن» (2).'),
        'رواه الترمذي، وقال: «حسن».',
      );
      expect(satu('مكور (1) الليل على النهار.'), 'مكور الليل على النهار.');
      expect(satu('وروي (يحذيك) بالياء.'), 'وروي (يحذيك) بالياء.');
    });

    test('ayat memakai ﴿ ﴾, rujukan surah diberi spasi', () {
      expect(
        satu('قال: {وتعاونوا على البر} [المائدة:2] وقد صح.'),
        'قال: ﴿وتعاونوا على البر﴾ [المائدة: 2] وقد صح.',
      );
    });

    test('shalawat jadi ﷺ, tanda hubungnya dibuang', () {
      expect(
        satu('قال رسول الله - صلى الله عليه وسلم - يقول.'),
        'قال رسول الله ﷺ يقول.',
      );
      expect(
        satu('قال النبي - صلى الله عليه وسلم: «لا».'),
        'قال النبي ﷺ: «لا».',
      );
      expect(
        satu('أبيات رسول الله صلى الله عليه وسلم - نار.'),
        'أبيات رسول الله ﷺ نار.',
      );
    });

    test('doa singkat tetap ditulis, tanda hubungnya dibuang', () {
      expect(
        satu('وعن أنس - رضي الله عنه - قال.'),
        'وعن أنس رضي الله عنه قال.',
      );
      expect(satu('وعن أنس - رضي الله عنه: أن.'), 'وعن أنس رضي الله عنه: أن.');
      expect(satu('يحكي عن الله - عز وجل - أنه.'), 'يحكي عن الله عز وجل أنه.');
    });

    test('tanda hubung doa tetap dibuang bila menempel ke tanda lain', () {
      expect(
        satu('قال رسول الله - صلى الله عليه وسلم -: لا.'),
        'قال رسول الله ﷺ: لا.',
      );
      expect(
        satu('قال: «أسباب رسول الله - صلى الله عليه وسلم -» .'),
        'قال: «أسباب رسول الله ﷺ».',
      );
      expect(
        satu('كان رسول الله- صلى الله عليه وسلم - يجمع.'),
        'كان رسول الله ﷺ يجمع.',
      );
      expect(
        satu('وعن أنس - رضي الله عنه -: أن. وعن جابر- رضي الله عنه - قال.'),
        'وعن أنس رضي الله عنه: أن. وعن جابر رضي الله عنه قال.',
      );
      expect(
        satu('بل من عند الله - عز وجل -»، وكان.'),
        'بل من عند الله عز وجل»، وكان.',
      );
    });

    test('kutip (( )), koma, dan titik koma Latin jadi tanda Arab', () {
      expect(
        satu('قال: ((إذا توضأ أحدكم , ثم لينثر ; فليوتر)) . ولمسلم ((توضأ)) .'),
        'قال: «إذا توضأ أحدكم، ثم لينثر؛ فليوتر». ولمسلم «توضأ».',
      );
    });

    test('tanda hubung penyisipan biasa tidak diubah', () {
      expect(
        satu('الثلث كثير - أو كبير - إنك.'),
        'الثلث كثير - أو كبير - إنك.',
      );
    });

    test('spasi di sekitar tanda baca dirapikan', () {
      expect(
        satu('« اللهم اغفر لي » . رواه مسلم'),
        '«اللهم اغفر لي». رواه مسلم',
      );
      expect(
        satu('إلى ربهم».رواه مسلم ، وقال.'),
        'إلى ربهم». رواه مسلم، وقال.',
      );
      expect(satu('وقل ... » وذكر نحوه.'), 'وقل ...» وذكر نحوه.');
    });

    test('huruf tak terlihat dibuang', () {
      expect(satu('اللهم وبح\u200dمدك.'), 'اللهم وبحمدك.');
    });

    test('penyeragaman ejaan hanya untuk kata utuh', () {
      expect(
        satu('عبد الرحمان بن عوف وللرحمان.', ejaan: {'الرحمان': 'الرحمن'}),
        'عبد الرحمن بن عوف وللرحمان.',
      );
    });
  });

  group('koreksi', () {
    const k = Koreksi(cari: 'وعن وائلة بن', ganti: 'وعن واثلة بن');

    test('diterapkan pada teks yang sudah rapi, juga pada judul', () {
      final h = _urai(
        '# الحمد لله.\n### \$ 227 - باب تحريم الغدر\n'
        '### | 1577 - \n# وعن وائلة بن الأسقع - رضي الله عنه - قال.\n',
        koreksi: const [
          k,
          Koreksi(cari: '227 - باب تحريم', ganti: '277 - باب تحريم'),
        ],
      );
      expect(h.bab[1].judul, '277 - باب تحريم الغدر');
      expect(h.bab[1].segmen.single, startsWith('1577 - وعن واثلة بن الأسقع'));
    });

    test('\\n di «cari» dan «ganti» = batas paragraf', () {
      final h = _urai(
        '### | 3 - \n# قال رسول الله:\n# ((ويل للأعقاب من النار)) .\n'
        '### | 39 - \n# ثم أمنا في ثوب.\n',
        koreksi: const [
          Koreksi(cari: 'رسول الله:\n«ويل', ganti: 'رسول الله: «ويل'),
          Koreksi(cari: 'أمنا في ثوب.', ganti: 'أمنا في ثوب.\nوفي لفظ.'),
        ],
      );
      expect(h.bab.single.judul, 'مقدمة');
      expect(h.bab.single.segmen, [
        '3 - قال رسول الله: «ويل للأعقاب من النار».',
        '39 - ثم أمنا في ثوب.',
        'وفي لفظ.',
      ]);
    });

    test('gagal bila teks yang dicari tidak ada', () {
      expect(
        () => _urai('# نص آخر.\n', koreksi: const [k]),
        throwsArgumentError,
      );
    });

    test('gagal bila teks yang dicari ada lebih dari satu', () {
      expect(
        () => _urai('# وعن وائلة بن. وعن وائلة بن.\n', koreksi: const [k]),
        throwsArgumentError,
      );
    });
  });

  test('tanda yang tidak dikenal dilaporkan', () {
    expect(_urai('# نص نظيف: ﴿ayat﴾.\n').peringatan, isNotEmpty);
    expect(_urai('# نص نظيف 12.\n').peringatan, isNotEmpty);
    expect(_urai('# نص نظيف [النساء: 12].\n').peringatan, isEmpty);
  });
}
