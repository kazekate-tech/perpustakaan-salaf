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

class Segmen {
  const Segmen({required this.nomor, required this.teks});
  final int nomor;
  final String teks;
}

/// "w. 676 H / 1277 M"; bagian yang kosong tidak ditampilkan.
String teksWafat(int? hijri, int? masehi) {
  final bagian = [
    if (hijri != null) '$hijri H',
    if (masehi != null) '$masehi M',
  ];
  return bagian.isEmpty ? '' : 'w. ${bagian.join(' / ')}';
}
