/// Pengubah teks mentah (wikitext) Wikisource menjadi daftar bab & segmen.
///
/// Aturan:
/// - Judul bagian (`== ... ==`, `=== ... ===`, dst.) memulai bab baru.
/// - Teks sebelum judul pertama masuk ke bab pembuka ([judulPembuka]).
/// - Setiap baris yang tidak kosong = satu segmen.
/// - Catatan kaki `<ref>`, kategori, tag HTML, dan format tebal/miring dibuang.
/// - Template yang dikenal diganti teksnya (mis. `{{صل}}` → ﷺ); template tata
///   letak dibuang diam-diam; template lain dibuang dan dicatat di [peringatan].
library;

import 'package:perpustakaan_salaf/data/kitab_data.dart';

class HasilUrai {
  HasilUrai(this.bab, this.peringatan);
  final List<BabData> bab;
  final List<String> peringatan;
}

/// Template yang diganti dengan teks tertentu.
const _templateTeks = {'صل': 'ﷺ', 'بسملة': 'بسم الله الرحمن الرحيم'};

/// Template yang isinya sama dengan namanya (doa singkat).
const _templateSamaNama = {
  'رحمه الله',
  'رحمه الله تعالى',
  'رضي الله عنه',
  'رضي الله عنها',
  'رضي الله عنهما',
  'رضي الله عنهم',
  'عليه السلام',
};

/// Template tata letak/keterangan halaman: dibuang tanpa peringatan.
const _templateTataLetak = {
  'تصفحية', 'رأسية', 'نثر', 'هامش', 'هامش2', 'فهرس مركزي', 'ويكيبيديا', //
  'انظر يسار', 'عنوان', 'مطبوعة',
};

final _ref = RegExp(r'<ref[^>/]*/>|<ref[^>]*>.*?</ref>', dotAll: true);
final _komentar = RegExp(r'<!--.*?-->', dotAll: true);
final _templateDalam = RegExp(r'\{\{([^{}]*)\}\}');
final _kataAjaib = RegExp(r'__[^_\s]+__');
final _kategori = RegExp(
  r'\[\[\s*(تصنيف|Category|ميديا|ملف|File)\s*:[^\]]*\]\]',
);
final _tautanAlias = RegExp(r'\[\[[^\]|]*\|([^\]]*)\]\]');
final _tautan = RegExp(r'\[\[([^\]]*)\]\]');
final _tebal = RegExp(r"'{2,}");
final _tagHtml = RegExp(r'</?[a-zA-Z][^>]*>');
final _judul = RegExp(r'^(=+)\s*(.+?)\s*\1\s*$');
final _spasi = RegExp(r'\s+');

HasilUrai uraiWikitext(
  String wiki, {
  required String judulPembuka,
  RegExp? polaBuang,
}) {
  final peringatan = <String>[];
  var teks = wiki.replaceAll(_komentar, '').replaceAll(_ref, '');

  // Buang template dari yang paling dalam, ulangi sampai habis.
  while (_templateDalam.hasMatch(teks)) {
    teks = teks.replaceAllMapped(_templateDalam, (m) {
      final isi = m.group(1)!;
      final nama = isi.split('|').first.trim();
      if (_templateTeks.containsKey(nama)) return _templateTeks[nama]!;
      if (_templateSamaNama.contains(nama)) return nama;
      if (!_templateTataLetak.contains(nama)) {
        peringatan.add('Template tidak dikenal dibuang: {{$isi}}');
      }
      return '';
    });
  }

  final bab = <BabData>[];
  var judulSekarang = judulPembuka;
  var segmen = <String>[];
  int? levelBuang;

  void tutupBab() {
    if (segmen.isNotEmpty) {
      bab.add(BabData(judul: judulSekarang, segmen: segmen));
    }
    segmen = <String>[];
  }

  for (final barisMentah in teks.split('\n')) {
    final baris = _bersihkanBaris(barisMentah);
    if (baris.isEmpty) continue;

    final j = _judul.firstMatch(baris);
    if (j != null) {
      final level = j.group(1)!.length;
      final judul = j.group(2)!.trim();
      if (levelBuang != null && level > levelBuang) continue;
      levelBuang = null;
      if (polaBuang != null && polaBuang.hasMatch(judul)) {
        levelBuang = level;
        continue;
      }
      tutupBab();
      judulSekarang = judul;
      continue;
    }
    if (levelBuang != null) continue;
    segmen.add(baris);
  }
  tutupBab();
  return HasilUrai(bab, peringatan);
}

String _bersihkanBaris(String baris) => baris
    .replaceAll(_kataAjaib, '')
    .replaceAll(_kategori, '')
    .replaceAllMapped(_tautanAlias, (m) => m.group(1)!)
    .replaceAllMapped(_tautan, (m) => m.group(1)!)
    .replaceAll(_tebal, '')
    .replaceAll(_tagHtml, '')
    .replaceAll(_spasi, ' ')
    .trim();

/// Membuang baris tertentu dari wikitext mentah (mis. paragraf yang
/// terduplikasi karena kesalahan suntingan di Wikisource).
///
/// [buang]: nomor baris (mulai 1) → awal teks baris itu. Bila awal teksnya
/// tidak cocok (file sumber berubah), dilempar [ArgumentError] supaya tidak
/// salah membuang.
String buangBaris(String wiki, Map<int, String> buang) {
  final baris = wiki.split('\n');
  for (final MapEntry(key: nomor, value: awal) in buang.entries) {
    if (nomor < 1 || nomor > baris.length) {
      throw ArgumentError('Baris $nomor tidak ada di sumber');
    }
    if (!baris[nomor - 1].trimLeft().startsWith(awal)) {
      throw ArgumentError(
        'Baris $nomor tidak diawali «$awal» — file sumber berubah?',
      );
    }
  }
  return [
    for (var i = 0; i < baris.length; i++)
      if (!buang.containsKey(i + 1)) baris[i],
  ].join('\n');
}
