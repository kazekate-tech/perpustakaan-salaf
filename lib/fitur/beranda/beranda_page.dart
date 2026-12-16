import 'package:material_ui/material_ui.dart';

import '../../core/tema.dart';

/// Beranda sementara (Tahap 0). Daftar kategori menyusul di Tahap 2.
class BerandaPage extends StatelessWidget {
  const BerandaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Perpustakaan Kitab Salaf')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.menu_book, size: 72, color: WarnaSalaf.emas),
              const SizedBox(height: 24),
              const Directionality(
                textDirection: TextDirection.rtl,
                child: Text(
                  'مكتبة كتب السلف',
                  style: TextStyle(fontSize: 32, color: WarnaSalaf.hijauTua),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Versi awal (Tahap 0).\nDaftar kitab akan segera hadir, in syaa Allah.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
