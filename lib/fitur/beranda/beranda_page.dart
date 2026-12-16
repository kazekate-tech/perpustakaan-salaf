import 'package:material_ui/material_ui.dart';

import '../../core/ornamen.dart';
import '../../core/tema.dart';
import '../../core/teks_arab.dart';
import '../../data/repositori_kitab.dart';
import '../daftar_kitab/daftar_kitab_page.dart';

/// Beranda: judul aplikasi dan 6 kategori.
class BerandaPage extends StatelessWidget {
  const BerandaPage({super.key, required this.repo});
  final RepositoriKitab repo;

  @override
  Widget build(BuildContext context) {
    final kategori = repo.daftarKategori();
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _Kepala()),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverGrid.count(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.15,
              children: [
                for (final k in kategori)
                  _KartuKategori(
                    kategori: k,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            DaftarKitabPage(repo: repo, kategori: k),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Kepala extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: WarnaSalaf.hijauTua,
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.paddingOf(context).top + 24,
        16,
        20,
      ),
      child: const Column(
        children: [
          TeksArab(
            'مكتبة كتب السلف',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 34, color: WarnaSalaf.krem),
          ),
          SizedBox(height: 4),
          Text(
            'Perpustakaan Kitab Salaf',
            style: TextStyle(
              fontSize: 18,
              color: WarnaSalaf.krem,
              letterSpacing: 0.5,
            ),
          ),
          SizedBox(height: 16),
          PitaOrnamen(),
        ],
      ),
    );
  }
}

class _KartuKategori extends StatelessWidget {
  const _KartuKategori({required this.kategori, required this.onTap});
  final Kategori kategori;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ada = kategori.jumlahKitab > 0;
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: WarnaSalaf.emas.withValues(alpha: 0.6)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          // FittedBox: tulisan mengecil sendiri bila tidak muat
          // (mis. ukuran huruf HP diperbesar), tidak meluber.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TeksArab(
                  kategori.namaAr,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    color: WarnaSalaf.hijauTua,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  kategori.namaId,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  ada ? '${kategori.jumlahKitab} kitab' : 'segera hadir',
                  style: TextStyle(
                    fontSize: 13,
                    color: ada ? WarnaSalaf.emas : Colors.black45,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
