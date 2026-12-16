import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:perpustakaan_salaf/data/penyiap_database.dart';

void main() {
  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync('salaf'));
  tearDown(() => tmp.deleteSync(recursive: true));

  Future<File> siapkan(
    String versi,
    List<int> isi, {
    void Function()? saatBaca,
  }) => siapkanDatabaseKitab(
    folder: tmp,
    bacaVersiAset: () async => versi,
    bacaBytesAset: () async {
      saatBaca?.call();
      return isi;
    },
  );

  test('menyalin database saat pertama kali', () async {
    final f = await siapkan('v1', [1, 2, 3]);
    expect(f.readAsBytesSync(), [1, 2, 3]);
  });

  test('tidak menyalin ulang bila versi sama', () async {
    await siapkan('v1', [1, 2, 3]);
    var dibaca = false;
    final f = await siapkan('v1', [9, 9], saatBaca: () => dibaca = true);
    expect(dibaca, isFalse);
    expect(f.readAsBytesSync(), [1, 2, 3]);
  });

  test('menyalin ulang bila versi aset berubah', () async {
    await siapkan('v1', [1, 2, 3]);
    final f = await siapkan('v2', [4, 5]);
    expect(f.readAsBytesSync(), [4, 5]);
  });

  test('menyalin ulang bila file database hilang', () async {
    final f1 = await siapkan('v1', [1, 2, 3]);
    f1.deleteSync();
    final f2 = await siapkan('v1', [1, 2, 3]);
    expect(f2.existsSync(), isTrue);
  });
}
