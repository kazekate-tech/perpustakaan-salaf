/// Membuat database `kitab.db` dari data JSON.
/// Dipakai oleh `tools/build_db.dart` dan pengujian. Tanpa import Flutter.
library;

import 'dart:convert';
import 'dart:io';

import 'package:sqlite3/sqlite3.dart';

import '../core/arab_normal.dart';
import 'kitab_data.dart';

/// Naikkan angka ini setiap kali struktur tabel kitab.db berubah.
const versiSkemaKitab = 1;

/// Struktur tabel kitab.db.
///
/// `segmen.nomor` = urutan segmen di dalam satu kitab (mulai 1). Bookmark,
/// catatan, dan posisi baca di user.db merujuk ke (kitab_id, nomor), bukan ke
/// `segmen.id`, supaya tetap cocok walaupun kitab.db dibuat ulang.
///
/// `segmen_fts` memakai tokenizer trigram: mencari potongan kata (minimal 3
/// huruf) tetap ketemu, misalnya "نيات" menemukan "بالنيات".
const skemaKitab = [
  '''CREATE TABLE kategori (
    id INTEGER PRIMARY KEY,
    slug TEXT NOT NULL UNIQUE,
    nama_id TEXT NOT NULL,
    nama_ar TEXT NOT NULL,
    urutan INTEGER NOT NULL)''',
  '''CREATE TABLE kitab (
    id TEXT PRIMARY KEY,
    kategori_id INTEGER NOT NULL REFERENCES kategori(id),
    judul_ar TEXT NOT NULL,
    judul_id TEXT NOT NULL,
    penulis_ar TEXT NOT NULL,
    penulis_id TEXT NOT NULL,
    wafat_h INTEGER,
    wafat_m INTEGER,
    sumber TEXT NOT NULL,
    lisensi TEXT NOT NULL)''',
  '''CREATE TABLE bab (
    id INTEGER PRIMARY KEY,
    kitab_id TEXT NOT NULL REFERENCES kitab(id),
    urutan INTEGER NOT NULL,
    judul TEXT NOT NULL)''',
  '''CREATE TABLE segmen (
    id INTEGER PRIMARY KEY,
    kitab_id TEXT NOT NULL REFERENCES kitab(id),
    bab_id INTEGER NOT NULL REFERENCES bab(id),
    nomor INTEGER NOT NULL,
    teks_asli TEXT NOT NULL,
    teks_polos TEXT NOT NULL)''',
  'CREATE INDEX idx_kitab_kategori ON kitab(kategori_id)',
  'CREATE INDEX idx_bab_kitab ON bab(kitab_id, urutan)',
  'CREATE UNIQUE INDEX idx_segmen_nomor ON segmen(kitab_id, nomor)',
  'CREATE INDEX idx_segmen_bab ON segmen(bab_id)',
  '''CREATE VIRTUAL TABLE segmen_fts USING fts5(
    teks_polos, content='segmen', content_rowid='id', tokenize='trigram')''',
];

/// Membuat tabel lalu mengisi [db] (harus kosong) dengan [kategori] dan [kitab].
void imporKitab(
  Database db,
  List<KategoriData> kategori,
  List<KitabData> kitab,
) {
  final idKategori = <String, int>{};
  for (final k in kategori) {
    if (idKategori.containsKey(k.slug)) {
      throw DataKitabTidakValid('kategori.json: slug "${k.slug}" ganda.');
    }
    idKategori[k.slug] = idKategori.length + 1;
  }
  final idKitab = <String>{};
  for (final k in kitab) {
    if (!idKategori.containsKey(k.kategori)) {
      throw DataKitabTidakValid(
        'Kitab "${k.id}": kategori "${k.kategori}" tidak ada di '
        'kategori.json (pilihan: ${idKategori.keys.join(', ')}).',
      );
    }
    if (!idKitab.add(k.id)) {
      throw DataKitabTidakValid(
        'id kitab "${k.id}" dipakai lebih dari sekali.',
      );
    }
  }

  db.execute('BEGIN');
  try {
    for (final sql in skemaKitab) {
      db.execute(sql);
    }
    final insKategori = db.prepare(
      'INSERT INTO kategori '
      '(id, slug, nama_id, nama_ar, urutan) VALUES (?,?,?,?,?)',
    );
    for (final k in kategori) {
      insKategori.execute([
        idKategori[k.slug],
        k.slug,
        k.namaId,
        k.namaAr,
        k.urutan,
      ]);
    }
    insKategori.close();

    final insKitab = db.prepare(
      'INSERT INTO kitab (id, kategori_id, judul_ar, '
      'judul_id, penulis_ar, penulis_id, wafat_h, wafat_m, sumber, lisensi) '
      'VALUES (?,?,?,?,?,?,?,?,?,?)',
    );
    final insBab = db.prepare(
      'INSERT INTO bab (kitab_id, urutan, judul) VALUES (?,?,?)',
    );
    final insSegmen = db.prepare(
      'INSERT INTO segmen '
      '(kitab_id, bab_id, nomor, teks_asli, teks_polos) VALUES (?,?,?,?,?)',
    );
    for (final k in kitab) {
      insKitab.execute([
        k.id, idKategori[k.kategori], k.judulAr, k.judulId, k.penulisAr, //
        k.penulisId, k.wafatH, k.wafatM, k.sumber, k.lisensi,
      ]);
      var nomor = 0;
      for (var i = 0; i < k.bab.length; i++) {
        insBab.execute([k.id, i + 1, k.bab[i].judul]);
        final babId = db.lastInsertRowId;
        for (final teks in k.bab[i].segmen) {
          nomor++;
          insSegmen.execute([k.id, babId, nomor, teks, normalisasiArab(teks)]);
        }
      }
    }
    insKitab.close();
    insBab.close();
    insSegmen.close();

    db.execute("INSERT INTO segmen_fts(segmen_fts) VALUES('rebuild')");
    db.execute('PRAGMA user_version = $versiSkemaKitab');
    db.execute('COMMIT');
  } catch (_) {
    db.execute('ROLLBACK');
    rethrow;
  }
}

class RingkasanImpor {
  RingkasanImpor(this.jumlahKitab, this.jumlahSegmen);
  final int jumlahKitab;
  final int jumlahSegmen;
}

/// Membaca `[folderData]/kategori.json` dan `[folderData]/kitab/*.json`,
/// lalu membuat file database baru di [output] (file lama ditimpa).
RingkasanImpor bangunDatabaseDariFolder(Directory folderData, File output) {
  final fileKategori = File('${folderData.path}/kategori.json');
  final kategori = (_bacaJson(fileKategori) as List)
      .map((e) => KategoriData.fromJson(e as Map<String, dynamic>))
      .toList();

  final folderKitab = Directory('${folderData.path}/kitab');
  final fileKitab =
      (folderKitab.existsSync() ? folderKitab.listSync() : <FileSystemEntity>[])
          .whereType<File>()
          .where((f) => f.path.endsWith('.json'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  final kitab = [
    for (final f in fileKitab)
      KitabData.fromJson(
        _bacaJson(f) as Map<String, dynamic>,
        asal: f.uri.pathSegments.last,
      ),
  ];

  output.parent.createSync(recursive: true);
  final sementara = File('${output.path}.sementara');
  if (sementara.existsSync()) sementara.deleteSync();
  final db = sqlite3.open(sementara.path);
  try {
    imporKitab(db, kategori, kitab);
    db.execute('VACUUM');
  } finally {
    db.close();
  }
  sementara.renameSync(output.path);
  final jumlahSegmen = kitab.fold<int>(
    0,
    (n, k) => n + k.bab.fold<int>(0, (m, b) => m + b.segmen.length),
  );
  return RingkasanImpor(kitab.length, jumlahSegmen);
}

Object? _bacaJson(File f) {
  try {
    return jsonDecode(f.readAsStringSync());
  } on FormatException catch (e) {
    throw DataKitabTidakValid(
      '${f.uri.pathSegments.last}: bukan JSON yang benar (${e.message}).',
    );
  }
}
