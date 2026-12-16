// Bantuan untuk pengujian: database kitab dari data uji.
import 'dart:convert';
import 'dart:io';

import 'package:perpustakaan_salaf/data/impor_kitab.dart';
import 'package:perpustakaan_salaf/data/kitab_data.dart';
import 'package:sqlite3/sqlite3.dart';

Database databaseUji() {
  final kategori =
      (jsonDecode(File('data/kategori.json').readAsStringSync()) as List)
          .map((e) => KategoriData.fromJson(e as Map<String, dynamic>))
          .toList();
  final kitab = KitabData.fromJson(
    jsonDecode(File('test/fixtures/kitab_uji.json').readAsStringSync())
        as Map<String, dynamic>,
    asal: 'kitab_uji.json',
  );
  final db = sqlite3.openInMemory();
  imporKitab(db, kategori, [kitab]);
  return db;
}
