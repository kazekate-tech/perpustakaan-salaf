/// Pengubah teks mentah (wikitext) Wikisource menjadi daftar bab & segmen.
///
/// Aturan:
/// - Judul bagian (`== ... ==`, `=== ... ===`, dst.) memulai bab baru.
///   Judul yang langsung diikuti judul lain (tanpa isi) digabung: "A • B".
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
const _templateTeks = {
  'صل': 'ﷺ',
  'ص': 'ﷺ', // قالب:ص = U+FDFA
  // Pengalihan ke قالب:ص (dicek di Wikisource 2026-12-17).
  'صلى': 'ﷺ',
  'صلل': 'ﷺ',
  'صل.': 'ﷺ',
  'بسملة': 'بسم الله الرحمن الرحيم',
};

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
  'انظر يسار', 'عنوان', 'مطبوعة', 'ترويسة', 'TextQuality',
  'SUBPAGENAME', // nama halaman, hanya dipakai di kategori
  'إغاثة اللهفان', // kotak navigasi kitab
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
  Map<String, String> isiTemplate = const {},
  int? levelBab,
}) {
  final peringatan = <String>[];
  var teks = wiki.replaceAll(_komentar, '').replaceAll(_ref, '');

  // Buang template dari yang paling dalam, ulangi sampai habis.
  while (_templateDalam.hasMatch(teks)) {
    teks = teks.replaceAllMapped(_templateDalam, (m) {
      final isi = m.group(1)!;
      final pengganti = isiTemplate[isi.trim()];
      if (pengganti != null) return pengganti;
      final nama = isi.split('|').first.trim();
      if (nama == 'قرآن') {
        final ayat = _teksAyat(isi);
        if (ayat != null) return '﴿$ayat﴾';
        peringatan.add('Ayat tanpa teks (isi lewat isi_template): {{$isi}}');
        return '';
      }
      if (nama == 'أبيات') return _teksAbyat(isi);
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
  var masihPembuka = true;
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
      // Judul seperti "==X===" (tanda = tidak seimbang) → buang sisa "=".
      final judul = j.group(2)!.replaceAll(RegExp(r'^=+|=+$'), '').trim();
      if (levelBab != null && level > levelBab && levelBuang == null) {
        // Sub-judul (mis. "فصل") menjadi paragraf biasa, bukan bab baru.
        segmen.add(judul);
        continue;
      }
      if (levelBuang != null && level > levelBuang) continue;
      levelBuang = null;
      if (polaBuang != null && polaBuang.hasMatch(judul)) {
        levelBuang = level;
        continue;
      }
      if (segmen.isEmpty && !masihPembuka) {
        // Judul tanpa isi (judul induk / beberapa judul untuk satu paragraf):
        // digabung dengan judul berikutnya supaya tidak hilang.
        judulSekarang = '$judulSekarang • $judul';
      } else {
        tutupBab();
        judulSekarang = judul;
      }
      masihPembuka = false;
      continue;
    }
    if (levelBuang != null) continue;
    segmen.add(baris);
  }
  tutupBab();
  return HasilUrai(bab, peringatan);
}

/// Template `{{أبيات|baris1\nbaris2}}`: satu bait per baris; dua
/// shathr (dipisah `\\`) disambung dengan " * ".
String _teksAbyat(String isi) {
  final param = isi.split('|').skip(1).where((p) => !p.contains('='));
  if (param.isEmpty) return '';
  return param.first
      .split('\n')
      .map((b) => b.split(r'\\').map((s) => s.trim()).join(' * '))
      .where((b) => b.isNotEmpty)
      .join('\n');
}

/// Teks ayat di template `{{قرآن|س=4|آ=48|teks}}`: parameter tanpa nama
/// yang bukan angka. null bila hanya berisi nomor (mis. `{{قرآن|9|65|1}}`).
String? _teksAyat(String isi) {
  final param = isi.split('|').skip(1).map((p) => p.trim());
  for (final p in param.toList().reversed) {
    if (p.isEmpty || p.contains('=') || RegExp(r'^[0-9٠-٩\s]+$').hasMatch(p)) {
      continue;
    }
    return p;
  }
  return null;
}

final _entitasAngka = RegExp(r'&#(x?)([0-9a-fA-F]+);');
const _entitasNama = {
  '&nbsp;': ' ',
  '&amp;': '&',
  '&lt;': '<',
  '&gt;': '>',
  '&quot;': '"',
};

String _bersihkanBaris(String baris) => _entitasNama.entries
    .fold(baris, (t, e) => t.replaceAll(e.key, e.value))
    .replaceAllMapped(
      _entitasAngka,
      (m) => String.fromCharCode(
        int.parse(m.group(2)!, radix: m.group(1)!.isEmpty ? 10 : 16),
      ),
    )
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
