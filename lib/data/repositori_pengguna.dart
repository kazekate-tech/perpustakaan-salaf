/// Data milik pengguna di `user.db`: posisi baca dan pengaturan.
/// (Bookmark & catatan menyusul di Tahap 5 lewat migrasi versi 2.)
library;

import 'package:sqlite3/sqlite3.dart';

const versiSkemaPengguna = 1;

const ukuranHurufMin = 18.0;
const ukuranHurufMaks = 44.0;
const ukuranHurufAwal = 26.0;
const pilihanFont = ['Amiri', 'Scheherazade New'];

/// Langkah migrasi; indeks 0 = dari versi 0 ke 1, dst.
/// JANGAN mengubah langkah lama — tambahkan langkah baru di akhir.
const _migrasi = [
  [
    '''CREATE TABLE posisi_baca (
      kitab_id TEXT PRIMARY KEY,
      nomor INTEGER NOT NULL,
      diperbarui INTEGER NOT NULL)''',
    '''CREATE TABLE pengaturan (
      kunci TEXT PRIMARY KEY,
      nilai TEXT NOT NULL)''',
  ],
];

class PosisiBaca {
  const PosisiBaca(this.kitabId, this.nomor, this.diperbarui);
  final String kitabId;
  final int nomor;
  final int diperbarui;
}

class Pengaturan {
  const Pengaturan({
    required this.ukuranHuruf,
    required this.modeMalam,
    required this.font,
  });

  static const awal = Pengaturan(
    ukuranHuruf: ukuranHurufAwal,
    modeMalam: false,
    font: 'Amiri',
  );

  final double ukuranHuruf;
  final bool modeMalam;
  final String font;

  Pengaturan salin({double? ukuranHuruf, bool? modeMalam, String? font}) =>
      Pengaturan(
        ukuranHuruf: ukuranHuruf ?? this.ukuranHuruf,
        modeMalam: modeMalam ?? this.modeMalam,
        font: font ?? this.font,
      );

  /// Nilai yang dijamin sah (ukuran dalam batas, font dikenal).
  Pengaturan get sah => Pengaturan(
    ukuranHuruf: ukuranHuruf.clamp(ukuranHurufMin, ukuranHurufMaks),
    modeMalam: modeMalam,
    font: pilihanFont.contains(font) ? font : 'Amiri',
  );
}

class RepositoriPengguna {
  RepositoriPengguna(this._db, {int Function()? jam})
    : _jam = jam ?? (() => DateTime.now().millisecondsSinceEpoch) {
    _jalankanMigrasi();
  }

  final Database _db;
  final int Function() _jam;

  void _jalankanMigrasi() {
    var versi = _db.select('PRAGMA user_version').first.values.first as int;
    while (versi < _migrasi.length) {
      _db.execute('BEGIN');
      for (final sql in _migrasi[versi]) {
        _db.execute(sql);
      }
      versi++;
      _db.execute('PRAGMA user_version = $versi');
      _db.execute('COMMIT');
    }
  }

  void simpanPosisi(String kitabId, int nomor) => _db.execute(
    'INSERT INTO posisi_baca (kitab_id, nomor, diperbarui) VALUES (?,?,?) '
    'ON CONFLICT(kitab_id) DO UPDATE SET nomor = excluded.nomor, '
    'diperbarui = excluded.diperbarui',
    [kitabId, nomor, _jam()],
  );

  PosisiBaca? posisi(String kitabId) => _satuPosisi(
    _db.select('SELECT * FROM posisi_baca WHERE kitab_id = ?', [kitabId]),
  );

  PosisiBaca? posisiTerakhir() => _satuPosisi(
    _db.select('SELECT * FROM posisi_baca ORDER BY diperbarui DESC LIMIT 1'),
  );

  PosisiBaca? _satuPosisi(ResultSet r) => r.isEmpty
      ? null
      : PosisiBaca(
          r.first['kitab_id'] as String,
          r.first['nomor'] as int,
          r.first['diperbarui'] as int,
        );

  Pengaturan bacaPengaturan() {
    final nilai = {
      for (final r in _db.select('SELECT kunci, nilai FROM pengaturan'))
        r['kunci'] as String: r['nilai'] as String,
    };
    const a = Pengaturan.awal;
    return Pengaturan(
      ukuranHuruf:
          double.tryParse(nilai['ukuran_huruf'] ?? '') ?? a.ukuranHuruf,
      modeMalam: (nilai['mode_malam'] ?? '0') == '1',
      font: nilai['font'] ?? a.font,
    ).sah;
  }

  void simpanPengaturan(Pengaturan p) {
    final s = p.sah;
    final stmt = _db.prepare(
      'INSERT OR REPLACE INTO pengaturan (kunci, nilai) VALUES (?, ?)',
    );
    stmt
      ..execute(['ukuran_huruf', '${s.ukuranHuruf}'])
      ..execute(['mode_malam', s.modeMalam ? '1' : '0'])
      ..execute(['font', s.font])
      ..close();
  }
}
