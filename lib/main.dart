import 'package:material_ui/material_ui.dart';

import 'core/tema.dart';
import 'fitur/beranda/beranda_page.dart';

void main() {
  runApp(const AplikasiSalaf());
}

class AplikasiSalaf extends StatelessWidget {
  const AplikasiSalaf({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Perpustakaan Kitab Salaf',
      debugShowCheckedModeBanner: false,
      theme: temaTerang(),
      darkTheme: temaGelap(),
      themeMode: ThemeMode.light,
      home: const BerandaPage(),
    );
  }
}
