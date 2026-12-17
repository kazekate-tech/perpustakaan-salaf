import 'package:flutter_test/flutter_test.dart';
import 'package:perpustakaan_salaf/data/repositori_pengguna.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  group('tanda & catatan', ujiTandaCatatan);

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

void ujiTandaCatatan() {
  late Database db;
  late RepositoriPengguna repo;
  var detik = 0;

  setUp(() {
    detik = 0;
    db = sqlite3.openInMemory();
    repo = RepositoriPengguna(db, jam: () => ++detik);
  });

  test('migrasi dari versi 1: data lama tetap ada, tabel baru dibuat', () {
    final lama = sqlite3.openInMemory();
    lama.execute(
      'CREATE TABLE posisi_baca (kitab_id TEXT PRIMARY KEY, '
      'nomor INTEGER NOT NULL, diperbarui INTEGER NOT NULL)',
    );
    lama.execute(
      'CREATE TABLE pengaturan (kunci TEXT PRIMARY KEY, nilai TEXT NOT NULL)',
    );
    lama.execute("INSERT INTO posisi_baca VALUES ('a', 5, 1)");
    lama.execute("INSERT INTO pengaturan VALUES ('mode_malam', '1')");
    lama.execute('PRAGMA user_version = 1');

    final r = RepositoriPengguna(lama);
    expect(lama.select('PRAGMA user_version').first.values.first, 2);
    expect(r.posisi('a')!.nomor, 5);
    expect(r.bacaPengaturan().modeMalam, isTrue);
    r.aturBookmark('a', 5, true);
    expect(r.adaBookmark('a', 5), isTrue);
  });

  test('bookmark: pasang, pasang lagi tidak dobel, lepas', () {
    expect(repo.adaBookmark('a', 2), isFalse);
    repo.aturBookmark('a', 2, true);
    repo.aturBookmark('a', 2, true);
    repo.aturBookmark('a', 4, true);
    repo.aturBookmark('b', 2, true);
    expect(repo.adaBookmark('a', 2), isTrue);
    expect(repo.bookmarkKitab('a'), {2, 4});
    repo.aturBookmark('a', 2, false);
    expect(repo.bookmarkKitab('a'), {4});
  });

  test('catatan: simpan, ubah, kosong = hapus, spasi dirapikan', () {
    expect(repo.catatan('a', 1), isNull);
    repo.simpanCatatan('a', 1, '  pelajari lagi  ');
    expect(repo.catatan('a', 1), 'pelajari lagi');
    repo.simpanCatatan('a', 1, 'sudah hafal');
    expect(repo.catatanKitab('a'), {1: 'sudah hafal'});
    repo.simpanCatatan('a', 1, '   ');
    expect(repo.catatan('a', 1), isNull);
  });

  test('semuaTanda: gabungan tanda & catatan, terbaru dulu', () {
    repo.aturBookmark('a', 1, true); // waktu 1
    repo.simpanCatatan('a', 2, 'catatan saja'); // 2
    repo.aturBookmark('b', 3, true); // 3
    repo.simpanCatatan('b', 3, 'tanda + catatan'); // 4
    final semua = repo.semuaTanda();
    expect(semua.map((e) => '${e.kitabId}${e.nomor}'), ['b3', 'a2', 'a1']);
    expect(semua[0].bookmark, isTrue);
    expect(semua[0].catatan, 'tanda + catatan');
    expect(semua[1].bookmark, isFalse);
    expect(semua[2].catatan, isNull);
    expect(repo.jumlahTanda(), 3);
  });

  test('hapusTanda menghapus tanda dan catatan paragraf itu saja', () {
    repo.aturBookmark('a', 1, true);
    repo.simpanCatatan('a', 1, 'x');
    repo.aturBookmark('a', 2, true);
    repo.hapusTanda('a', 1);
    expect(repo.adaBookmark('a', 1), isFalse);
    expect(repo.catatan('a', 1), isNull);
    expect(repo.jumlahTanda(), 1);
  });
}
