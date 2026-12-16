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
