import 'package:material_ui/material_ui.dart';

/// Warna-warna dasar aplikasi: tenang, tanpa gambar makhluk bernyawa.
class WarnaSalaf {
  static const hijauTua = Color(0xFF1F4D3A);
  static const krem = Color(0xFFF7F1E3);
  static const emas = Color(0xFFB8955A);
  static const malam = Color(0xFF14201B);
  static const kartuMalam = Color(0xFF1E2D26);
  static const teksMalam = Color(0xFFE8E0CC);
}

const _appBar = AppBarTheme(
  backgroundColor: WarnaSalaf.hijauTua,
  foregroundColor: WarnaSalaf.krem,
  centerTitle: true,
);

ThemeData temaTerang() => ThemeData(
  // Huruf Arab di tengah teks biasa (mis. sumber kitab, catatan) memakai Amiri.
  fontFamilyFallback: const ['Amiri'],
  colorScheme: ColorScheme.fromSeed(
    seedColor: WarnaSalaf.hijauTua,
    primary: WarnaSalaf.hijauTua,
    secondary: WarnaSalaf.emas,
    surface: WarnaSalaf.krem,
  ),
  scaffoldBackgroundColor: WarnaSalaf.krem,
  appBarTheme: _appBar,
);

ThemeData temaGelap() => ThemeData(
  // Huruf Arab di tengah teks biasa (mis. sumber kitab, catatan) memakai Amiri.
  fontFamilyFallback: const ['Amiri'],
  colorScheme: ColorScheme.fromSeed(
    seedColor: WarnaSalaf.hijauTua,
    brightness: Brightness.dark,
    primary: WarnaSalaf.emas,
    secondary: WarnaSalaf.emas,
    surface: WarnaSalaf.malam,
    onSurface: WarnaSalaf.teksMalam,
  ),
  scaffoldBackgroundColor: WarnaSalaf.malam,
  appBarTheme: _appBar,
);

bool _malam(BuildContext c) => Theme.of(c).brightness == Brightness.dark;

/// Latar kartu: putih (siang) / hijau gelap (malam).
Color warnaKartu(BuildContext c) =>
    _malam(c) ? WarnaSalaf.kartuMalam : Colors.white;

/// Warna judul Arab: hijau tua (siang) / emas (malam).
Color warnaAksen(BuildContext c) =>
    _malam(c) ? WarnaSalaf.emas : WarnaSalaf.hijauTua;

/// Teks keterangan yang lebih redup.
Color warnaRedup(BuildContext c) => _malam(c) ? Colors.white60 : Colors.black54;
