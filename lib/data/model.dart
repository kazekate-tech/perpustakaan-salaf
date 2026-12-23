/// Data yang ditampilkan di layar (hasil query kitab.db).
library;

class Kategori {
  const Kategori({
    required this.slug,
    required this.namaId,
    required this.namaAr,
    required this.jumlahKitab,
  });
  final String slug;
  final String namaId;
  final String namaAr;
  final int jumlahKitab;
}

class KitabRingkas {
  const KitabRingkas({
    required this.id,
    required this.judulAr,
    required this.judulId,
    required this.penulisAr,
    required this.penulisId,
    required this.wafatH,
    required this.wafatM,
    required this.sumber,
    required this.lisensi,
  });
  final String id;
  final String judulAr;
  final String judulId;
  final String penulisAr;
  final String penulisId;
  final int? wafatH;
  final int? wafatM;
  final String sumber;
  final String lisensi;
}

class Bab {
  const Bab({
    required this.id,
    required this.urutan,
    required this.judul,
    required this.jumlahSegmen,
  });
  final int id;
  final int urutan;
  final String judul;
  final int jumlahSegmen;
}

final _nomorDiJudul = RegExp(r'(?:^|• )(\d+) - ');

/// Nomor tiap bab untuk ditampilkan. Kitab yang judul babnya sudah bernomor
/// («70 - باب …») memakai nomor itu, dan bab tanpa nomor (mukadimah) → null.
/// Kitab lain memakai nomor urut.
List<int?> nomorTampilBab(List<Bab> bab) {
  final nomor = [
    for (final b in bab)
      int.tryParse(_nomorDiJudul.firstMatch(b.judul)?.group(1) ?? ''),
  ];
  return nomor.any((n) => n != null) ? nomor : [for (final b in bab) b.urutan];
}

class Segmen {
  const Segmen({required this.nomor, required this.teks});
  final int nomor;
  final String teks;
}

/// Satu paragraf yang cocok dengan kata kunci pencarian.
class HasilCari {
  const HasilCari({
    required this.kitab,
    required this.babId,
    required this.babJudul,
    required this.nomor,
    required this.teks,
  });
  final KitabRingkas kitab;
  final int babId;
  final String babJudul;
  final int nomor;

  /// Teks asli (berharakat) paragraf tersebut.
  final String teks;
}

class HasilPencarian {
  const HasilPencarian({
    required this.kata,
    required this.hasil,
    required this.terpotong,
  });

  /// Kosong (belum mengetik / kurang dari 3 huruf).
  static const kosong = HasilPencarian(kata: [], hasil: [], terpotong: false);

  /// Kata kunci yang sudah dinormalkan, untuk menandai (sorot) hasil.
  final List<String> kata;
  final List<HasilCari> hasil;

  /// true bila hasil sebenarnya lebih banyak dari batas yang ditampilkan.
  final bool terpotong;

  /// true bila kata kunci terlalu pendek untuk dicari.
  bool get terlaluPendek => kata.isEmpty;
}

/// "w. 676 H / 1277 M"; bagian yang kosong tidak ditampilkan.
String teksWafat(int? hijri, int? masehi) {
  final bagian = [
    if (hijri != null) '$hijri H',
    if (masehi != null) '$masehi M',
  ];
  return bagian.isEmpty ? '' : 'w. ${bagian.join(' / ')}';
}
