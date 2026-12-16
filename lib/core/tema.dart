import 'package:material_ui/material_ui.dart';

/// Warna-warna dasar aplikasi: tenang, tanpa gambar makhluk bernyawa.
class WarnaSalaf {
  static const hijauTua = Color(0xFF1F4D3A);
  static const krem = Color(0xFFF7F1E3);
  static const emas = Color(0xFFB8955A);
  static const malam = Color(0xFF14201B);
}

ThemeData temaTerang() => ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: WarnaSalaf.hijauTua,
        primary: WarnaSalaf.hijauTua,
        secondary: WarnaSalaf.emas,
        surface: WarnaSalaf.krem,
      ),
      scaffoldBackgroundColor: WarnaSalaf.krem,
      appBarTheme: const AppBarTheme(
        backgroundColor: WarnaSalaf.hijauTua,
        foregroundColor: WarnaSalaf.krem,
        centerTitle: true,
      ),
    );

ThemeData temaGelap() => ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: WarnaSalaf.hijauTua,
        brightness: Brightness.dark,
        secondary: WarnaSalaf.emas,
        surface: WarnaSalaf.malam,
      ),
      scaffoldBackgroundColor: WarnaSalaf.malam,
    );
