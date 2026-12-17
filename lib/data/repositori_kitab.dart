/// Semua query ke kitab.db untuk layar-layar aplikasi.
library;

import 'package:sqlite3/sqlite3.dart';

import 'model.dart';

export 'model.dart';

class RepositoriKitab {
  RepositoriKitab(this._db);
  final Database _db;

  List<Kategori> daftarKategori() => _db
      .select(
        'SELECT k.slug, k.nama_id, k.nama_ar, '
        '(SELECT COUNT(*) FROM kitab WHERE kategori_id = k.id) AS jumlah '
        'FROM kategori k ORDER BY k.urutan, k.id',
      )
      .map(
        (r) => Kategori(
          slug: r['slug'] as String,
          namaId: r['nama_id'] as String,
          namaAr: r['nama_ar'] as String,
          jumlahKitab: r['jumlah'] as int,
        ),
      )
      .toList();

  List<KitabRingkas> kitabDalamKategori(String slug) => _db
      .select(
        'SELECT b.* FROM kitab b JOIN kategori k ON k.id = b.kategori_id '
        'WHERE k.slug = ? ORDER BY b.wafat_h IS NULL, b.wafat_h, b.judul_ar',
        [slug],
      )
      .map(_keKitab)
      .toList();

  KitabRingkas? kitab(String id) {
    final r = _db.select('SELECT * FROM kitab WHERE id = ?', [id]);
    return r.isEmpty ? null : _keKitab(r.first);
  }

  List<Bab> daftarBab(String kitabId) => _db
      .select(
        'SELECT b.id, b.urutan, b.judul, '
        '(SELECT COUNT(*) FROM segmen WHERE bab_id = b.id) AS jumlah '
        'FROM bab b WHERE b.kitab_id = ? ORDER BY b.urutan',
        [kitabId],
      )
      .map(
        (r) => Bab(
          id: r['id'] as int,
          urutan: r['urutan'] as int,
          judul: r['judul'] as String,
          jumlahSegmen: r['jumlah'] as int,
        ),
      )
      .toList();

  List<Segmen> segmenBab(int babId) => _db
      .select(
        'SELECT nomor, teks_asli FROM segmen WHERE bab_id = ? ORDER BY nomor',
        [babId],
      )
      .map(
        (r) => Segmen(nomor: r['nomor'] as int, teks: r['teks_asli'] as String),
      )
      .toList();

  /// Bab yang memuat segmen bernomor [nomor]; null bila tidak ada.
  Bab? babDenganNomor(String kitabId, int nomor) {
    final r = _db.select(
      'SELECT bab_id FROM segmen WHERE kitab_id = ? AND nomor = ?',
      [kitabId, nomor],
    );
    if (r.isEmpty) return null;
    final babId = r.first['bab_id'] as int;
    return daftarBab(kitabId).where((b) => b.id == babId).firstOrNull;
  }

  KitabRingkas _keKitab(Row r) => KitabRingkas(
    id: r['id'] as String,
    judulAr: r['judul_ar'] as String,
    judulId: r['judul_id'] as String,
    penulisAr: r['penulis_ar'] as String,
    penulisId: r['penulis_id'] as String,
    wafatH: r['wafat_h'] as int?,
    wafatM: r['wafat_m'] as int?,
    sumber: r['sumber'] as String,
    lisensi: r['lisensi'] as String,
  );
}
