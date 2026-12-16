// Skrip impor: data/kategori.json + data/kitab/*.json  →  assets/db/kitab.db
//
// Cara menjalankan (dari folder proyek):
//   dart run tools/build_db.dart
//
// Pilihan: dart run tools/build_db.dart <folder-data> <file-output>
import 'dart:io';

import 'package:crypto/crypto.dart';

import 'package:perpustakaan_salaf/data/impor_kitab.dart';
import 'package:perpustakaan_salaf/data/kitab_data.dart';

void main(List<String> args) {
  final folderData = Directory(args.isNotEmpty ? args[0] : 'data');
  final output = File(args.length > 1 ? args[1] : 'assets/db/kitab.db');
  try {
    final r = bangunDatabaseDariFolder(folderData, output);
    // Penanda versi: aplikasi menyalin ulang database bila isinya berubah.
    final versi = sha1.convert(output.readAsBytesSync()).toString();
    File('${output.parent.path}/kitab.versi').writeAsStringSync(versi);
    stdout.writeln(
      'Selesai: ${r.jumlahKitab} kitab, ${r.jumlahSegmen} segmen '
      '→ ${output.path}',
    );
  } on DataKitabTidakValid catch (e) {
    stderr.writeln('GAGAL: ${e.pesan}');
    exitCode = 1;
  }
}
