// Bantuan untuk pengujian: database kitab dari data uji.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Size;
import 'package:perpustakaan_salaf/data/impor_kitab.dart';
import 'package:perpustakaan_salaf/data/kitab_data.dart';
import 'package:perpustakaan_salaf/data/layanan.dart';
import 'package:perpustakaan_salaf/data/repositori_kitab.dart';
import 'package:perpustakaan_salaf/data/repositori_pengguna.dart';
import 'package:perpustakaan_salaf/main.dart';
import 'package:sqlite3/sqlite3.dart';

/// [tambahan]: kitab lain selain kitab uji bawaan.
Database databaseUji({List<KitabData> tambahan = const []}) {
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
  imporKitab(db, kategori, [kitab, ...tambahan]);
  return db;
}

/// Layanan lengkap (kitab uji + user.db kosong di memori).
Layanan layananUji({
  RepositoriPengguna? pengguna,
  List<KitabData> tambahan = const [],
}) => Layanan(
  kitab: RepositoriKitab(databaseUji(tambahan: tambahan)),
  pengguna: pengguna ?? RepositoriPengguna(sqlite3.openInMemory()),
);

/// Ukuran layar seperti HP Android biasa (360 x 800).
void layarHp(WidgetTester t) {
  t.view.physicalSize = const Size(1080, 2400);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
}

Future<void> bukaAplikasi(WidgetTester t, [Layanan? layanan]) async {
  layarHp(t);
  final l = layanan ?? layananUji();
  await t.pumpWidget(AplikasiSalaf(bukaLayanan: () async => l));
  await t.pumpAndSettle();
}
