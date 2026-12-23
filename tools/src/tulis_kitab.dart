import 'dart:convert';
import 'dart:io';

import 'package:perpustakaan_salaf/data/kitab_data.dart';

/// Menulis hasil konversi ke `data/kitab/<id>.json` setelah formatnya
/// diperiksa. [meta] = isi file .meta.json tanpa bagian "_konversi".
void tulisKitab(
  Map<String, dynamic> meta,
  List<BabData> bab, {
  required String asal,
}) {
  final kitab = {
    ...meta,
    'bab': [
      for (final b in bab) {'judul': b.judul, 'segmen': b.segmen},
    ],
  };
  try {
    KitabData.fromJson(kitab, asal: asal); // periksa format
  } on DataKitabTidakValid catch (e) {
    stderr.writeln('GAGAL: ${e.pesan}');
    exitCode = 1;
    return;
  }
  final out = File('data/kitab/${meta['id']}.json');
  out.writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(kitab)}\n',
  );
  final jumlahSegmen = bab.fold<int>(0, (n, b) => n + b.segmen.length);
  stdout.writeln(
    'Selesai: ${bab.length} bab, $jumlahSegmen segmen → ${out.path}',
  );
}
