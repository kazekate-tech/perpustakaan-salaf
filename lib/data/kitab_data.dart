/// Model data kitab sesuai format JSON di `data/kitab/*.json`.
/// Tidak meng-import Flutter agar bisa dipakai skrip `tools/build_db.dart`.
library;

/// Dilempar kalau isi file JSON kitab/kategori tidak sesuai format.
class DataKitabTidakValid implements Exception {
  DataKitabTidakValid(this.pesan);
  final String pesan;
  @override
  String toString() => 'Data kitab tidak valid: $pesan';
}

final _polaId = RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$');

String _wajibTeks(Map<String, dynamic> j, String kolom, String asal) {
  final v = j[kolom];
  if (v is! String || v.trim().isEmpty) {
    throw DataKitabTidakValid('$asal: kolom "$kolom" wajib diisi (teks).');
  }
  return v.trim();
}

int? _angkaOpsional(Map<String, dynamic> j, String kolom, String asal) {
  final v = j[kolom];
  if (v == null) return null;
  if (v is! int) {
    throw DataKitabTidakValid('$asal: kolom "$kolom" harus berupa angka.');
  }
  return v;
}

class KategoriData {
  KategoriData({
    required this.slug,
    required this.namaId,
    required this.namaAr,
    required this.urutan,
  });

  factory KategoriData.fromJson(
    Map<String, dynamic> j, {
    String asal = 'kategori.json',
  }) {
    return KategoriData(
      slug: _wajibTeks(j, 'slug', asal),
      namaId: _wajibTeks(j, 'nama_id', asal),
      namaAr: _wajibTeks(j, 'nama_ar', asal),
      urutan: _angkaOpsional(j, 'urutan', asal) ?? 0,
    );
  }

  final String slug;
  final String namaId;
  final String namaAr;
  final int urutan;
}

class BabData {
  BabData({required this.judul, required this.segmen});
  final String judul;
  final List<String> segmen;
}

class KitabData {
  KitabData({
    required this.id,
    required this.kategori,
    required this.judulAr,
    required this.judulId,
    required this.penulisAr,
    required this.penulisId,
    required this.wafatH,
    required this.wafatM,
    required this.sumber,
    required this.lisensi,
    required this.bab,
  });

  /// [asal] = nama file, dipakai di pesan kesalahan supaya mudah dicari.
  factory KitabData.fromJson(Map<String, dynamic> j, {required String asal}) {
    final id = _wajibTeks(j, 'id', asal);
    if (!_polaId.hasMatch(id)) {
      throw DataKitabTidakValid(
        '$asal: "id" hanya boleh huruf kecil, angka, '
        'dan tanda "-" (contoh: arbain-nawawi).',
      );
    }
    final babJson = j['bab'];
    if (babJson is! List || babJson.isEmpty) {
      throw DataKitabTidakValid('$asal: "bab" wajib berisi minimal satu bab.');
    }
    final bab = <BabData>[];
    for (var i = 0; i < babJson.length; i++) {
      final b = babJson[i];
      final tempat = '$asal, bab ke-${i + 1}';
      if (b is! Map<String, dynamic>) {
        throw DataKitabTidakValid('$tempat: format bab tidak dikenali.');
      }
      final seg = b['segmen'];
      if (seg is! List || seg.isEmpty) {
        throw DataKitabTidakValid(
          '$tempat: "segmen" wajib berisi minimal satu teks.',
        );
      }
      final daftar = <String>[];
      for (var k = 0; k < seg.length; k++) {
        final s = seg[k];
        if (s is! String || s.trim().isEmpty) {
          throw DataKitabTidakValid(
            '$tempat, segmen ke-${k + 1}: teks kosong.',
          );
        }
        daftar.add(s.trim());
      }
      bab.add(BabData(judul: _wajibTeks(b, 'judul', tempat), segmen: daftar));
    }
    return KitabData(
      id: id,
      kategori: _wajibTeks(j, 'kategori', asal),
      judulAr: _wajibTeks(j, 'judul_ar', asal),
      judulId: _wajibTeks(j, 'judul_id', asal),
      penulisAr: _wajibTeks(j, 'penulis_ar', asal),
      penulisId: _wajibTeks(j, 'penulis_id', asal),
      wafatH: _angkaOpsional(j, 'wafat_h', asal),
      wafatM: _angkaOpsional(j, 'wafat_m', asal),
      sumber: _wajibTeks(j, 'sumber', asal),
      lisensi: _wajibTeks(j, 'lisensi', asal),
      bab: bab,
    );
  }

  final String id;
  final String kategori;
  final String judulAr;
  final String judulId;
  final String penulisAr;
  final String penulisId;
  final int? wafatH;
  final int? wafatM;
  final String sumber;
  final String lisensi;
  final List<BabData> bab;
}
