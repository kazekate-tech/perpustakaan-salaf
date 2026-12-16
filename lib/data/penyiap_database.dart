/// Menyalin `kitab.db` dari aset APK ke folder aplikasi bila perlu.
///
/// SQLite tidak bisa membuka file langsung dari dalam APK, jadi file disalin
/// dulu. Penyalinan hanya dilakukan bila file belum ada atau versi aset
/// (`assets/db/kitab.versi`, berisi SHA1 database) berbeda dengan yang tersimpan.
library;

import 'dart:io';

const namaFileDatabase = 'kitab.db';
const _namaFileVersi = 'kitab.versi';

Future<File> siapkanDatabaseKitab({
  required Directory folder,
  required Future<String> Function() bacaVersiAset,
  required Future<List<int>> Function() bacaBytesAset,
}) async {
  final fileDb = File('${folder.path}/$namaFileDatabase');
  final fileVersi = File('${folder.path}/$_namaFileVersi');
  final versiAset = (await bacaVersiAset()).trim();

  final versiTersimpan = fileVersi.existsSync()
      ? fileVersi.readAsStringSync().trim()
      : null;
  if (fileDb.existsSync() && versiTersimpan == versiAset) return fileDb;

  folder.createSync(recursive: true);
  final sementara = File('${fileDb.path}.baru');
  await sementara.writeAsBytes(await bacaBytesAset(), flush: true);
  await sementara.rename(fileDb.path);
  await fileVersi.writeAsString(versiAset, flush: true);
  return fileDb;
}
