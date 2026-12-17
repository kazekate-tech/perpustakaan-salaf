import 'package:flutter_test/flutter_test.dart';
import 'package:perpustakaan_salaf/data/repositori_pengguna.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  late Database db;
  late RepositoriPengguna repo;
  var detik = 0;

  setUp(() {
    detik = 0;
    db = sqlite3.openInMemory();
    repo = RepositoriPengguna(db, jam: () => ++detik);
  });

  test('migrasi membuat tabel dan user_version', () {
    expect(
      db.select('PRAGMA user_version').first.values.first,
      versiSkemaPengguna,
    );
    final tabel = db
        .select("SELECT name FROM sqlite_master WHERE type='table'")
        .map((r) => r['name'])
        .toSet();
    expect(tabel, containsAll(['posisi_baca', 'pengaturan']));
  });

  test('membuka ulang database yang sudah dimigrasi tidak error', () {
    repo.simpanPosisi('a', 3);
    final lagi = RepositoriPengguna(db);
    expect(lagi.posisi('a')!.nomor, 3);
  });

  test('posisi: belum ada → null; simpan; perbarui', () {
    expect(repo.posisi('a'), isNull);
    repo.simpanPosisi('a', 3);
    expect(repo.posisi('a')!.nomor, 3);
    repo.simpanPosisi('a', 7);
    expect(repo.posisi('a')!.nomor, 7);
  });

  test('posisiTerakhir: kitab yang paling akhir dibaca', () {
    expect(repo.posisiTerakhir(), isNull);
    repo.simpanPosisi('a', 3);
    repo.simpanPosisi('b', 1);
    expect(repo.posisiTerakhir()!.kitabId, 'b');
    repo.simpanPosisi('a', 4);
    expect(repo.posisiTerakhir()!.kitabId, 'a');
    expect(repo.posisiTerakhir()!.nomor, 4);
  });

  test('pengaturan: nilai awal', () {
    final p = repo.bacaPengaturan();
    expect(p.ukuranHuruf, ukuranHurufAwal);
    expect(p.modeMalam, isFalse);
    expect(p.font, 'Amiri');
  });

  test('pengaturan: tersimpan dan terbaca lagi', () {
    repo.simpanPengaturan(
      const Pengaturan(
        ukuranHuruf: 30,
        modeMalam: true,
        font: 'Scheherazade New',
      ),
    );
    final p = RepositoriPengguna(db).bacaPengaturan();
    expect(p.ukuranHuruf, 30);
    expect(p.modeMalam, isTrue);
    expect(p.font, 'Scheherazade New');
  });

  test('pengaturan: ukuran dibatasi 18–44, font tak dikenal → Amiri', () {
    repo.simpanPengaturan(
      const Pengaturan(ukuranHuruf: 99, modeMalam: false, font: 'X'),
    );
    expect(repo.bacaPengaturan().ukuranHuruf, ukuranHurufMaks);
    expect(repo.bacaPengaturan().font, 'Amiri');
    repo.simpanPengaturan(
      const Pengaturan(ukuranHuruf: 2, modeMalam: false, font: 'Amiri'),
    );
    expect(repo.bacaPengaturan().ukuranHuruf, ukuranHurufMin);
  });
}
