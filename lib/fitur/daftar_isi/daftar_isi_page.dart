import 'package:material_ui/material_ui.dart';

import '../../core/tema.dart';
import '../../core/teks_arab.dart';
import '../../data/repositori_kitab.dart';

/// Daftar isi (bab-bab) sebuah kitab.
class DaftarIsiPage extends StatelessWidget {
  const DaftarIsiPage({super.key, required this.repo, required this.kitab});
  final RepositoriKitab repo;
  final KitabRingkas kitab;

  @override
  Widget build(BuildContext context) {
    final bab = repo.daftarBab(kitab.id);
    final wafat = teksWafat(kitab.wafatH, kitab.wafatM);
    return Scaffold(
      appBar: AppBar(
        title: Text(kitab.judulId, overflow: TextOverflow.ellipsis),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Container(
            color: WarnaSalaf.hijauTua.withValues(alpha: 0.06),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TeksArab(
                  kitab.judulAr,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 28,
                    color: WarnaSalaf.hijauTua,
                  ),
                ),
                const SizedBox(height: 4),
                TeksArab(
                  kitab.penulisAr,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 4),
                Text(
                  wafat.isEmpty
                      ? kitab.penulisId
                      : '${kitab.penulisId} · $wafat',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.black54),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(
              'Daftar Isi',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
          for (final b in bab)
            ListTile(
              leading: CircleAvatar(
                backgroundColor: WarnaSalaf.emas.withValues(alpha: 0.2),
                foregroundColor: WarnaSalaf.hijauTua,
                child: Text('${b.urutan}'),
              ),
              title: TeksArab(b.judul, style: const TextStyle(fontSize: 20)),
              subtitle: Text('${b.jumlahSegmen} paragraf'),
              onTap: () => ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Halaman pembaca hadir di versi berikutnya (Tahap 3).',
                    ),
                  ),
                ),
            ),
          const Divider(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Sumber: ${kitab.sumber}\nLisensi: ${kitab.lisensi}',
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ),
        ],
      ),
    );
  }
}
