/// Pengubah teks OpenITI (format "mARkdown") menjadi daftar bab & segmen.
///
/// Aturan:
/// - Teks dibaca mulai dari judul `### | <mulai>`; semua yang sebelumnya
///   (data berkas, kata pengantar penyunting modern) tidak ikut.
/// - `### $ n - باب …` memulai bab; `### | (n) - كتاب …` (atau `### $ n - كتاب`)
///   = judul induk, digabung dengan bab berikutnya ("كتاب … • n - باب …").
/// - `### | كتاب …` dan `### | باب …` tanpa nomor juga judul bab.
/// - `### | n - ` = nomor hadits, ditempel di awal paragraf berikutnya.
/// - `### | [ص: n]` = pergantian halaman cetakan: paragraf disambung lagi,
///   kecuali halaman sebelumnya berakhir dengan titik.
/// - `### | …` lainnya adalah potongan kalimat (dzikir yang dicetak tebal),
///   disambung ke kalimat sebelum dan sesudahnya.
/// - Penanda `PageV..P..`, `ms…`, dan nomor catatan kaki `(n)` dibuang.
/// - Paragraf milik penyunting modern dibuang lewat daftar nomor baris.
library;

import 'package:perpustakaan_salaf/data/kitab_data.dart';

import 'wikisource.dart' show HasilUrai;

/// Perbaikan salah ketik di sumber: [cari] harus ada tepat satu kali di
/// seluruh kitab (judul + segmen, setelah dirapikan), lalu diganti [ganti].
/// Di keduanya, `\n` berarti batas paragraf.
class Koreksi {
  const Koreksi({required this.cari, required this.ganti});
  final String cari;
  final String ganti;
}

const _akhirKepala = '#META#Header#End#';
const _basmalah = 'بسم الله الرحمن الرحيم';

final _penanda = RegExp(r' ?PageV\d+P\d+|ms\d+ ?|\u200d|</?[a-zA-Z]+>');
final _catatanKaki = RegExp(r' *\(\d+\)');
final _judulBab = RegExp(r'^### \$ *(.+)$');
final _judulKitab = RegExp(r'^### (?:\| *|\$ *\d+ )- *(كتاب .+)$');
final _judulPolos = RegExp(r'^### \| *((?:كتاب|باب) .+)$');
final _nomorHadits = RegExp(r'^### \| *(\d+) *- *$');
final _halaman = RegExp(r'^### \| *\[ص: \d+\] *$');
final _potongan = RegExp(r'^### \| ?(.*)$');
final _paragraf = RegExp(r'^#(?!#) ?(.*)$');
final _hanyaTitik = RegExp(r'^[ .]*$');
final _bait = RegExp(r'^([^.«»،:]+ [^.«»،:]+) \.\.\. ([^.«»،:]+ [^.«»،:]+)$');

final _huruf = RegExp(r'[\u0621-\u064A]');
final _awalHuruf = RegExp(r'^[\u0621-\u064A]');
final _akhirHuruf = RegExp(r'[\u0621-\u064A]$');
final _akhirHurufTunggal = RegExp(r'(^|[^\u0621-\u064A])[\u0621-\u064A]$');
final _awalTandaBaca = RegExp(r'^[:.،؛؟!»)]');
final _akhirKalimat = RegExp(r'[.؟!]$');
final _akhirParagraf = RegExp(r'[.؟!:»}\])"]$');

/// [buangBaris]: nomor baris di berkas (mulai 1) → awal teks paragraf itu.
/// Paragrafnya tidak ikut. Bila awal teksnya tidak cocok (berkas berubah) atau
/// barisnya bukan awal paragraf kitab, dilempar [ArgumentError].
HasilUrai uraiOpenIti(
  String teks, {
  required String mulai,
  Set<int> judulLanjutan = const {},
  Map<String, String> ejaan = const {},
  List<Koreksi> koreksi = const [],
  Map<int, String> buangBaris = const {},
}) {
  final baris = _barisUtuh(teks);
  final awal = [
    for (var i = 0; i < baris.length; i++)
      if (baris[i].teks.trim() == '### | $mulai') i,
  ];
  if (awal.length != 1) {
    throw ArgumentError(
      'Judul «$mulai» ditemukan ${awal.length} kali (harus 1)',
    );
  }

  final p = _Penyusun(mulai, judulLanjutan);
  final belumDibuang = {...buangBaris};
  for (final (:nomor, :teks) in baris.skip(awal.single + 1)) {
    final awalan = belumDibuang.remove(nomor);
    if (awalan == null) {
      p.baca(teks);
    } else if (teks.startsWith('# $awalan')) {
      p._tutupParagraf();
    } else {
      throw ArgumentError('Baris $nomor tidak diawali «$awalan»');
    }
  }
  if (belumDibuang.isNotEmpty) {
    throw ArgumentError(
      'Bukan awal paragraf kitab: baris ${belumDibuang.keys.join(', ')}',
    );
  }
  p.tutupBab();

  final bab = _terapkanKoreksi([
    for (final b in p.bab)
      BabData(
        judul: _rapikan(b.judul, ejaan),
        segmen: [for (final s in b.segmen) _rapikan(s, ejaan)],
      ),
  ], koreksi);
  return HasilUrai(bab, [...p.peringatan, ..._periksaSisa(bab)]);
}

/// Isi berkas setelah kepala: baris sambungan `~~` disatukan dengan baris di
/// atasnya, penanda dibuang, nomor baris di berkas tetap diingat.
List<({int nomor, String teks})> _barisUtuh(String berkas) {
  final hasil = <({int nomor, String teks})>[];
  final semua = berkas.split('\n');
  for (var i = semua.indexOf(_akhirKepala) + 1; i < semua.length; i++) {
    if (semua[i].startsWith('~~') && hasil.isNotEmpty) {
      final (:nomor, :teks) = hasil.removeLast();
      hasil.add((nomor: nomor, teks: '$teks ${semua[i].substring(2)}'));
    } else {
      hasil.add((nomor: i + 1, teks: semua[i]));
    }
  }
  return [
    for (final (:nomor, :teks) in hasil)
      (
        nomor: nomor,
        teks: teks.replaceAll(_penanda, '').replaceAll(_catatanKaki, ''),
      ),
  ];
}

/// Menyusun baris demi baris menjadi bab dan paragraf yang utuh.
class _Penyusun {
  _Penyusun(this._judul, this._judulLanjutan);

  final Set<int> _judulLanjutan;
  final bab = <BabData>[];
  final peringatan = <String>[];

  String _judul;
  var _judulBelumLengkap = false;
  var _segmen = <String>[];
  var _nomor = ''; // "12 - ", menunggu paragraf berikutnya
  String? _isi; // paragraf yang sedang disusun
  String? _sambung; // pemisah ke paragraf berikutnya; null = tidak dipaksa

  void baca(String baris) {
    if (baris.trim().isEmpty || baris.trim() == '#') return;
    if ((_judulKitab.firstMatch(baris) ??
            _judulPolos.firstMatch(baris) ??
            _judulBab.firstMatch(baris))
        case final m?) {
      return _judulBaru(m.group(1)!.trim());
    }
    if (_nomorHadits.firstMatch(baris) case final m?) {
      _tutupParagraf();
      _nomor = '${m.group(1)} - ';
      return;
    }
    if (_halaman.hasMatch(baris)) {
      final isi = _isi?.trimRight();
      if (isi != null && !_akhirKalimat.hasMatch(isi)) _sambung ??= ' ';
      return;
    }
    if (_potongan.firstMatch(baris) case final m?) {
      return _tambahPotongan(m.group(1)!);
    }
    if (_paragraf.firstMatch(baris) case final m?) {
      return _tambahParagraf(m.group(1)!.trim());
    }
    peringatan.add('Baris tidak dikenal: $baris');
  }

  void _judulBaru(String judul) {
    _tutupParagraf();
    if (_segmen.isEmpty) {
      _judul = '$_judul • $judul';
    } else {
      tutupBab();
      _judul = judul;
    }
    final nomor = int.tryParse(judul.split(' ').first);
    _judulBelumLengkap = _judulLanjutan.contains(nomor);
  }

  void _tambahPotongan(String potongan) {
    if (_hanyaTitik.hasMatch(potongan)) return;
    final isi = _isi?.trimRight();
    final p = potongan.trim();
    if (isi == null) {
      _mulaiParagraf(p);
    } else {
      final rapat =
          _awalTandaBaca.hasMatch(p) ||
          (_akhirHurufTunggal.hasMatch(isi) && _awalHuruf.hasMatch(p));
      _isi = rapat ? '$isi$p' : '$isi $p';
    }
    // Tanpa spasi di ujung = kata terbelah di tengah («الذ» + «ي أرسلت»).
    _sambung = _akhirHuruf.hasMatch(potongan) ? '' : ' ';
  }

  void _tambahParagraf(String p) {
    if (_judulBelumLengkap) {
      _judul = '$_judul $p';
      _judulBelumLengkap = false;
      return;
    }
    final isi = _isi;
    final sambung =
        _sambung ??
        (isi == null || _utuh(isi) || _bait.hasMatch(p) ? null : ' ');
    if (isi == null || sambung == null) {
      _tutupParagraf();
      _mulaiParagraf(p);
    } else {
      _isi = '$isi$sambung$p';
    }
    _sambung = null;
  }

  bool _utuh(String isi) =>
      _akhirParagraf.hasMatch(isi) || isi == _basmalah || _bait.hasMatch(isi);

  void _mulaiParagraf(String p) {
    _isi = '$_nomor$p';
    _nomor = '';
  }

  void _tutupParagraf() {
    if (_isi case final isi?) _segmen.add(isi);
    _isi = null;
    _sambung = null;
  }

  void tutupBab() {
    _tutupParagraf();
    if (_segmen.isNotEmpty) bab.add(BabData(judul: _judul, segmen: _segmen));
    _segmen = <String>[];
  }
}

final _shalawat = RegExp(r'(?: ?-)? صلى الله عليه وسلم(?: -(?=[ :.،؛؟!»]|$))?');
// Doa singkat yang di cetakan berupa simbol; tanda hubung di kiri-kanannya
// hanya ada di versi digital.
final _doaSingkat = RegExp(
  r' ?- ((?:رضي الله|رحمه الله|رحمهما الله|تعالى|عز وجل|عليه السلام|'
  r'عليهما السلام|عليهم السلام|صلوات الله وسلامه عليه)[^-:.،؛؟!»«]*?) *'
  r'(?: -(?=[ :.،؛؟!»]|$)|(?=[:.،؛؟!»]))',
);
final _spasi = RegExp(r'\s+');
final _spasiSebelumTanda = RegExp(r' +([،؛:؟!»﴾\])]|\.(?!\.))');
final _spasiSetelahBuka = RegExp(r'([«﴿(\[]) +');
final _tandaTanpaSpasi = RegExp(
  r'([.،؛:؟!»﴾\])])(?=[\u0621-\u064A«﴿(\[]|(?<=:)\d)',
);
final _bukaTanpaSpasi = RegExp(r'([\u0621-\u064A])(?=[«﴿(\[])');

String _rapikan(String teks, Map<String, String> ejaan) {
  var t = teks
      .replaceAll(_spasi, ' ')
      .replaceAllMapped(_bait, (m) => '${m[1]} * ${m[2]}')
      .replaceAll('{', '﴿')
      .replaceAll('}', '﴾')
      .replaceAll('((', '«')
      .replaceAll('))', '»')
      .replaceAll(',', '،')
      .replaceAll(';', '؛')
      .replaceAll(_shalawat, ' ﷺ')
      .replaceAllMapped(_doaSingkat, (m) => ' ${m[1]}')
      .replaceAllMapped(_spasiSebelumTanda, (m) => m[1]!)
      .replaceAllMapped(_spasiSetelahBuka, (m) => m[1]!)
      .replaceAllMapped(_tandaTanpaSpasi, (m) => '${m[1]} ')
      .replaceAllMapped(_bukaTanpaSpasi, (m) => '${m[1]} ')
      .replaceAll(_spasi, ' ')
      .trim();
  for (final MapEntry(key: dari, value: ke) in ejaan.entries) {
    t = t.replaceAll(
      RegExp('(?<!${_huruf.pattern})$dari(?!${_huruf.pattern})'),
      ke,
    );
  }
  return t;
}

List<BabData> _terapkanKoreksi(List<BabData> bab, List<Koreksi> koreksi) {
  // Satu bab = satu teks: judul dan paragraf-paragrafnya dipisah '\n'.
  var teks = [
    for (final b in bab) [b.judul, ...b.segmen].join('\n'),
  ];
  for (final k in koreksi) {
    final jumlah = teks.fold(0, (n, t) => n + k.cari.allMatches(t).length);
    if (jumlah != 1) {
      throw ArgumentError('Koreksi «${k.cari}» cocok $jumlah kali (harus 1)');
    }
    teks = [for (final t in teks) t.replaceFirst(k.cari, k.ganti)];
  }
  return [
    for (final [judul, ...segmen] in teks.map((t) => t.split('\n')))
      BabData(judul: judul, segmen: segmen),
  ];
}

final _nomorDanRujukan = RegExp(r'(?:^|(?<=• ))\d+ - |\[[^\]]*\]');
final _tidakDikenal = RegExp(
  r'[^\u0621-\u063A\u0641-\u0652 .،؛:؟!«»﴿﴾()\[\]"*•ﷺ-]',
);

/// Tanda yang seharusnya sudah tidak ada (angka, huruf Latin, penanda format).
List<String> _periksaSisa(List<BabData> bab) => [
  for (final b in bab)
    for (final t in [b.judul, ...b.segmen])
      if (_tidakDikenal.firstMatch(t.replaceAll(_nomorDanRujukan, ''))
          case final m?)
        'Tanda «${m[0]}» tersisa di «${b.judul}»: $t',
];
