/// Data milik pengguna di `user.db`: posisi baca, pengaturan, tanda
/// (bookmark), dan catatan pribadi.
library;

import 'package:sqlite3/sqlite3.dart';

const versiSkemaPengguna = 2;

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
  // Versi 2 (Tahap 5): tanda & catatan pribadi.
  [
    '''CREATE TABLE bookmark (
      kitab_id TEXT NOT NULL,
      nomor INTEGER NOT NULL,
      dibuat INTEGER NOT NULL,
      PRIMARY KEY (kitab_id, nomor))''',
    '''CREATE TABLE catatan (
      kitab_id TEXT NOT NULL,
      nomor INTEGER NOT NULL,
      isi TEXT NOT NULL,
      dibuat INTEGER NOT NULL,
      diperbarui INTEGER NOT NULL,
      PRIMARY KEY (kitab_id, nomor))''',
  ],
];

class PosisiBaca {
  const PosisiBaca(this.kitabId, this.nomor, this.diperbarui);
  final String kitabId;
  final int nomor;
  final int diperbarui;
}

/// Satu paragraf yang ditandai dan/atau diberi catatan.
class TandaPengguna {
  const TandaPengguna({
    required this.kitabId,
    required this.nomor,
    required this.bookmark,
    required this.catatan,
    required this.waktu,
  });
  final String kitabId;
  final int nomor;
  final bool bookmark;

  /// null bila tidak ada catatan.
  final String? catatan;

  /// Waktu terakhir ditandai / catatan diubah.
  final int waktu;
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

  // ---------- Tanda (bookmark) ----------

  bool adaBookmark(String kitabId, int nomor) => _db.select(
    'SELECT 1 FROM bookmark WHERE kitab_id = ? AND nomor = ?',
    [kitabId, nomor],
  ).isNotEmpty;

  void aturBookmark(String kitabId, int nomor, bool aktif) => aktif
      ? _db.execute(
          'INSERT OR IGNORE INTO bookmark (kitab_id, nomor, dibuat) '
          'VALUES (?,?,?)',
          [kitabId, nomor, _jam()],
        )
      : _db.execute('DELETE FROM bookmark WHERE kitab_id = ? AND nomor = ?', [
          kitabId,
          nomor,
        ]);

  /// Nomor paragraf bertanda di satu kitab.
  Set<int> bookmarkKitab(String kitabId) => {
    for (final r in _db.select(
      'SELECT nomor FROM bookmark WHERE kitab_id = ?',
      [kitabId],
    ))
      r['nomor'] as int,
  };

  // ---------- Catatan ----------

  String? catatan(String kitabId, int nomor) {
    final r = _db.select(
      'SELECT isi FROM catatan WHERE kitab_id = ? AND nomor = ?',
      [kitabId, nomor],
    );
    return r.isEmpty ? null : r.first['isi'] as String;
  }

  /// Simpan catatan; isi kosong (atau hanya spasi) = hapus catatan.
  void simpanCatatan(String kitabId, int nomor, String isi) {
    final bersih = isi.trim();
    if (bersih.isEmpty) {
      _db.execute('DELETE FROM catatan WHERE kitab_id = ? AND nomor = ?', [
        kitabId,
        nomor,
      ]);
      return;
    }
    final t = _jam();
    _db.execute(
      'INSERT INTO catatan (kitab_id, nomor, isi, dibuat, diperbarui) '
      'VALUES (?,?,?,?,?) ON CONFLICT(kitab_id, nomor) DO UPDATE SET '
      'isi = excluded.isi, diperbarui = excluded.diperbarui',
      [kitabId, nomor, bersih, t, t],
    );
  }

  /// Catatan di satu kitab: nomor paragraf → isi.
  Map<int, String> catatanKitab(String kitabId) => {
    for (final r in _db.select(
      'SELECT nomor, isi FROM catatan WHERE kitab_id = ?',
      [kitabId],
    ))
      r['nomor'] as int: r['isi'] as String,
  };

  // ---------- Gabungan ----------

  /// Semua paragraf bertanda dan/atau bercatatan, terbaru dulu.
  List<TandaPengguna> semuaTanda() => _db
      .select('''
        SELECT u.kitab_id, u.nomor, b.dibuat AS b_waktu, c.isi,
               c.diperbarui AS c_waktu,
               MAX(COALESCE(b.dibuat, 0), COALESCE(c.diperbarui, 0)) AS waktu
        FROM (SELECT kitab_id, nomor FROM bookmark
              UNION SELECT kitab_id, nomor FROM catatan) u
        LEFT JOIN bookmark b ON b.kitab_id = u.kitab_id AND b.nomor = u.nomor
        LEFT JOIN catatan c ON c.kitab_id = u.kitab_id AND c.nomor = u.nomor
        ORDER BY waktu DESC, u.kitab_id, u.nomor''')
      .map(
        (r) => TandaPengguna(
          kitabId: r['kitab_id'] as String,
          nomor: r['nomor'] as int,
          bookmark: r['b_waktu'] != null,
          catatan: r['isi'] as String?,
          waktu: r['waktu'] as int,
        ),
      )
      .toList();

  int jumlahTanda() =>
      _db.select('''
        SELECT COUNT(*) AS n FROM (SELECT kitab_id, nomor FROM bookmark
          UNION SELECT kitab_id, nomor FROM catatan)''').first['n']
          as int;

  /// Hapus tanda DAN catatan satu paragraf.
  void hapusTanda(String kitabId, int nomor) {
    aturBookmark(kitabId, nomor, false);
    simpanCatatan(kitabId, nomor, '');
  }
}
