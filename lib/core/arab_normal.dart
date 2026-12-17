/// Penyeragam teks Arab untuk pencarian.
///
/// Dipakai bersama oleh skrip impor (saat membuat `teks_polos`) dan aplikasi
/// (saat mengolah kata kunci). Keduanya HARUS memakai fungsi yang sama supaya
/// pencarian tidak terpengaruh harakat atau variasi penulisan huruf.
///
/// File ini sengaja tidak meng-import Flutter agar bisa dipakai skrip Dart biasa.
library;

// Harakat, tanwin, syaddah, sukun, dll. (U+064B–U+065F), alif khanjariyah
// (U+0670), tanda kecil (U+0610–U+061A), tanda waqaf Al-Quran (U+06D6–U+06ED),
// dan tatwil (U+0640).
final _tandaDibuang = RegExp(
  '[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640]',
);

const _gantiHuruf = {
  'أ': 'ا', 'إ': 'ا', 'آ': 'ا', 'ٱ': 'ا', //
  'ى': 'ي', 'ی': 'ي', 'ئ': 'ي', //
  'ؤ': 'و',
  'ة': 'ه',
  'ک': 'ك',
};

final _spasi = RegExp(r'\s+');

/// Mengubah [teks] menjadi bentuk "polos": tanpa harakat, huruf diseragamkan,
/// spasi dirapikan. Contoh: `إِنَّمَا الْأَعْمَالُ` → `انما الاعمال`.
String normalisasiArab(String teks) {
  final tanpaTanda = teks.replaceAll(_tandaDibuang, '');
  final buf = StringBuffer();
  for (final rune in tanpaTanda.runes) {
    final huruf = String.fromCharCode(rune);
    buf.write(_gantiHuruf[huruf] ?? huruf);
  }
  return buf.toString().replaceAll(_spasi, ' ').trim();
}

/// Hasil [petakanPolos]: teks polos + asal tiap hurufnya di teks asli.
class PetaPolos {
  const PetaPolos(this.polos, this.asal);

  /// Sama persis dengan `normalisasiArab(teksAsli)`.
  final String polos;

  /// `asal[i]` = indeks huruf ke-i dari [polos] di dalam teks asli.
  final List<int> asal;
}

final _spasiSatu = RegExp(r'\s');

/// Seperti [normalisasiArab], tetapi juga mencatat letak tiap huruf polos di
/// teks asli, supaya kata yang ditemukan di teks polos bisa ditandai di teks
/// berharakat.
PetaPolos petakanPolos(String asli) {
  final buf = StringBuffer();
  final asal = <int>[];
  int? spasiTertunda;
  for (var i = 0; i < asli.length; i++) {
    final c = asli[i];
    if (_tandaDibuang.hasMatch(c)) continue;
    if (_spasiSatu.hasMatch(c)) {
      if (buf.isNotEmpty) spasiTertunda ??= i;
      continue;
    }
    if (spasiTertunda != null) {
      buf.write(' ');
      asal.add(spasiTertunda);
      spasiTertunda = null;
    }
    buf.write(_gantiHuruf[c] ?? c);
    asal.add(i);
  }
  return PetaPolos(buf.toString(), asal);
}

/// Rentang huruf [awal, akhir) di sebuah teks.
class Rentang {
  const Rentang(this.awal, this.akhir);
  final int awal;
  final int akhir;

  @override
  bool operator ==(Object other) =>
      other is Rentang && other.awal == awal && other.akhir == akhir;

  @override
  int get hashCode => Object.hash(awal, akhir);

  @override
  String toString() => 'Rentang($awal, $akhir)';
}

/// Letak semua [kataPolos] (sudah dinormalkan) di dalam teks [asli].
/// Harakat yang menempel setelah huruf terakhir ikut masuk rentang.
/// Hasil urut dan tidak saling tumpang-tindih.
List<Rentang> cariRentang(String asli, List<String> kataPolos) {
  final peta = petakanPolos(asli);
  final semua = <Rentang>[];
  for (final kata in kataPolos) {
    if (kata.isEmpty) continue;
    var dari = 0;
    while (true) {
      final s = peta.polos.indexOf(kata, dari);
      if (s < 0) break;
      final awal = peta.asal[s];
      var akhir = peta.asal[s + kata.length - 1] + 1;
      while (akhir < asli.length && _tandaDibuang.hasMatch(asli[akhir])) {
        akhir++;
      }
      semua.add(Rentang(awal, akhir));
      dari = s + kata.length;
    }
  }
  semua.sort((a, b) => a.awal.compareTo(b.awal));
  final gabung = <Rentang>[];
  for (final r in semua) {
    if (gabung.isNotEmpty && r.awal <= gabung.last.akhir) {
      final t = gabung.removeLast();
      gabung.add(Rentang(t.awal, r.akhir > t.akhir ? r.akhir : t.akhir));
    } else {
      gabung.add(r);
    }
  }
  return gabung;
}

/// Potongan teks pendek di sekitar kecocokan pertama, untuk daftar hasil.
class Cuplikan {
  const Cuplikan(this.teks, this.rentang);
  final String teks;
  final List<Rentang> rentang;
}

const _elipsis = '…';

/// Memotong [asli] di sekitar rentang pertama ([sebelum] huruf sebelum dan
/// [sesudah] huruf sesudahnya), di batas kata, dengan "…" di bagian yang
/// dipotong. Rentang ikut digeser.
Cuplikan buatCuplikan(
  String asli,
  List<Rentang> rentang, {
  int sebelum = 60,
  int sesudah = 160,
}) {
  if (rentang.isEmpty || asli.length <= sebelum + sesudah) {
    return Cuplikan(asli, rentang);
  }
  final pertama = rentang.first;
  var a = pertama.awal - sebelum;
  if (a <= 0) {
    a = 0;
  } else {
    final spasi = asli.indexOf(' ', a);
    a = (spasi < 0 || spasi >= pertama.awal) ? a : spasi + 1;
  }
  var b = pertama.akhir + sesudah;
  if (b >= asli.length) {
    b = asli.length;
  } else {
    final spasi = asli.lastIndexOf(' ', b);
    b = spasi > pertama.akhir ? spasi : b;
  }
  final depan = a > 0 ? '$_elipsis ' : '';
  final teks =
      '$depan${asli.substring(a, b)}${b < asli.length ? ' $_elipsis' : ''}';
  final geser = depan.length - a;
  return Cuplikan(teks, [
    for (final r in rentang)
      if (r.akhir > a && r.awal < b)
        Rentang(
          (r.awal < a ? a : r.awal) + geser,
          (r.akhir > b ? b : r.akhir) + geser,
        ),
  ]);
}
