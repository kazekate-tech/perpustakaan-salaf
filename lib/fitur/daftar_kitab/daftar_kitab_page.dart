import 'package:material_ui/material_ui.dart';

import '../../core/tema.dart';
import '../../core/teks_arab.dart';
import '../../data/repositori_kitab.dart';
import '../daftar_isi/daftar_isi_page.dart';

/// Daftar kitab dalam satu kategori.
class DaftarKitabPage extends StatelessWidget {
  const DaftarKitabPage({
    super.key,
    required this.repo,
    required this.kategori,
  });
  final RepositoriKitab repo;
  final Kategori kategori;

  @override
  Widget build(BuildContext context) {
    final daftar = repo.kitabDalamKategori(kategori.slug);
    return Scaffold(
      appBar: AppBar(title: Text(kategori.namaId)),
      body: daftar.isEmpty
          ? const _Kosong()
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: daftar.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) => KartuKitab(
                kitab: daftar[i],
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => DaftarIsiPage(repo: repo, kitab: daftar[i]),
                  ),
                ),
              ),
            ),
    );
  }
}

class KartuKitab extends StatelessWidget {
  const KartuKitab({super.key, required this.kitab, this.onTap});
  final KitabRingkas kitab;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final wafat = teksWafat(kitab.wafatH, kitab.wafatM);
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: WarnaSalaf.emas.withValues(alpha: 0.5)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TeksArab(
                kitab.judulAr,
                style: const TextStyle(
                  fontSize: 24,
                  color: WarnaSalaf.hijauTua,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                kitab.judulId,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                wafat.isEmpty ? kitab.penulisId : '${kitab.penulisId} · $wafat',
                style: const TextStyle(fontSize: 14, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Kosong extends StatelessWidget {
  const _Kosong();

  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(
      padding: EdgeInsets.all(32),
      child: Text(
        'Belum ada kitab di kategori ini.\nIn syaa Allah segera ditambahkan.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 16, color: Colors.black54),
      ),
    ),
  );
}
