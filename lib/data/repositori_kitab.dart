/// Semua query ke kitab.db untuk layar-layar aplikasi.
library;

import 'package:sqlite3/sqlite3.dart';

import '../core/arab_normal.dart';
import 'model.dart';

export 'model.dart';

/// Kata kunci minimal 3 huruf (batas tokenizer trigram).
const minHurufCari = 3;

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

  /// Semua kitab (untuk halaman "Tentang"), urut kategori lalu wafat.
  List<KitabRingkas> semuaKitab() => _db
      .select(
        'SELECT b.* FROM kitab b JOIN kategori k ON k.id = b.kategori_id '
        'ORDER BY k.urutan, b.wafat_h IS NULL, b.wafat_h, b.judul_ar',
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

  /// Teks paragraf bernomor [nomor]; null bila tidak ada.
  Segmen? segmen(String kitabId, int nomor) {
    final r = _db.select(
      'SELECT nomor, teks_asli FROM segmen WHERE kitab_id = ? AND nomor = ?',
      [kitabId, nomor],
    );
    return r.isEmpty
        ? null
        : Segmen(nomor: nomor, teks: r.first['teks_asli'] as String);
  }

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

  /// Cari [kueri] di semua kitab, tidak terpengaruh harakat.
  ///
  /// Kata ≥ 3 huruf dicari lewat indeks FTS5 trigram (semua harus ada).
  /// Kata < 3 huruf hanya ikut menyaring. Bila tidak ada kata ≥ 3 huruf,
  /// hasilnya [HasilPencarian.kosong].
  HasilPencarian cari(String kueri, {int batas = 200}) {
    final kata = normalisasiArab(kueri).split(' ').toSet().toList();
    final panjang = [
      for (final k in kata)
        if (k.length >= minHurufCari) k,
    ];
    final pendek = [
      for (final k in kata)
        if (k.isNotEmpty && k.length < minHurufCari) k,
    ];
    if (panjang.isEmpty) return HasilPencarian.kosong;

    final cocok = panjang
        .map((k) => '"${k.replaceAll('"', '""')}"')
        .join(' AND ');
    final saring = pendek.map((_) => ' AND instr(s.teks_polos, ?) > 0').join();
    final baris = _db.select(
      'SELECT k.*, s.nomor, s.teks_asli, s.bab_id, b.judul AS bab_judul '
      'FROM segmen_fts f '
      'JOIN segmen s ON s.id = f.rowid '
      'JOIN bab b ON b.id = s.bab_id '
      'JOIN kitab k ON k.id = s.kitab_id '
      'WHERE segmen_fts MATCH ?$saring '
      'ORDER BY k.wafat_h IS NULL, k.wafat_h, k.judul_ar, s.nomor '
      'LIMIT ?',
      [cocok, ...pendek, batas + 1],
    );
    final kitabMemo = <String, KitabRingkas>{};
    final hasil = [
      for (final r in baris.take(batas))
        HasilCari(
          kitab: kitabMemo.putIfAbsent(r['id'] as String, () => _keKitab(r)),
          babId: r['bab_id'] as int,
          babJudul: r['bab_judul'] as String,
          nomor: r['nomor'] as int,
          teks: r['teks_asli'] as String,
        ),
    ];
    return HasilPencarian(
      kata: panjang,
      hasil: hasil,
      terpotong: baris.length > batas,
    );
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
