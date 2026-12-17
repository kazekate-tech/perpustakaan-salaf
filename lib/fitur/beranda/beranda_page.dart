import 'package:material_ui/material_ui.dart';

import '../../core/ornamen.dart';
import '../../core/tema.dart';
import '../../core/teks_arab.dart';
import '../../data/layanan.dart';
import '../../data/repositori_kitab.dart';
import '../daftar_kitab/daftar_kitab_page.dart';
import '../pembaca/pembaca_page.dart';
import '../pencarian/pencarian_page.dart';
import '../tanda/tanda_page.dart';
import '../tentang/tentang_page.dart';

/// Beranda: judul aplikasi, kartu "Lanjutkan bacaan", dan 6 kategori.
class BerandaPage extends StatefulWidget {
  const BerandaPage({super.key});

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  /// Buka halaman lain, lalu muat ulang Beranda saat kembali
  /// (supaya kartu "Lanjutkan bacaan" selalu terbaru).
  Future<void> _buka(Widget halaman) async {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => halaman));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final layanan = Layanan.dari(context);
    final kategori = layanan.kitab.daftarKategori();
    final lanjut = _bacaanTerakhir(layanan);
    final jumlahTanda = layanan.pengguna.jumlahTanda();
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _Kepala(
              onCari: () => _buka(const PencarianPage()),
              onTentang: () => _buka(const TentangPage()),
            ),
          ),
          if (lanjut != null)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              sliver: SliverToBoxAdapter(
                child: _KartuLanjutkan(
                  bacaan: lanjut,
                  onTap: () => _buka(
                    PembacaPage(
                      kitab: lanjut.kitab,
                      babId: lanjut.bab.id,
                      nomor: lanjut.nomor,
                    ),
                  ),
                ),
              ),
            ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16, lanjut == null ? 16 : 12, 16, 0),
            sliver: SliverToBoxAdapter(
              child: _KartuTanda(
                jumlah: jumlahTanda,
                onTap: () => _buka(const TandaPage()),
              ),
            ),
          ),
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
                    onTap: () => _buka(DaftarKitabPage(kategori: k)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class BacaanTerakhir {
  const BacaanTerakhir(this.kitab, this.bab, this.nomor);
  final KitabRingkas kitab;
  final Bab bab;
  final int nomor;
}

/// Posisi baca terakhir yang masih sah (kitab & segmennya masih ada).
BacaanTerakhir? _bacaanTerakhir(Layanan l) {
  final p = l.pengguna.posisiTerakhir();
  if (p == null) return null;
  final kitab = l.kitab.kitab(p.kitabId);
  final bab = l.kitab.babDenganNomor(p.kitabId, p.nomor);
  if (kitab == null || bab == null) return null;
  return BacaanTerakhir(kitab, bab, p.nomor);
}

class _Kepala extends StatelessWidget {
  const _Kepala({required this.onCari, required this.onTentang});
  final VoidCallback onCari;
  final VoidCallback onTentang;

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
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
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
              const SizedBox(height: 16),
              const PitaOrnamen(),
              const SizedBox(height: 16),
              _KotakCari(onTap: onCari),
            ],
          ),
          Positioned(
            top: -16,
            right: -8,
            child: IconButton(
              key: const Key('buka-tentang'),
              tooltip: 'Tentang aplikasi',
              icon: const Icon(Icons.info_outline, color: WarnaSalaf.krem),
              onPressed: onTentang,
            ),
          ),
        ],
      ),
    );
  }
}

/// Kotak "Cari" di Beranda; diketuk → halaman pencarian.
class _KotakCari extends StatelessWidget {
  const _KotakCari({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      key: const Key('buka-pencarian'),
      color: WarnaSalaf.krem,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Icon(Icons.search, color: WarnaSalaf.hijauTua),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Cari teks Arab di semua kitab…',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: WarnaSalaf.hijauTua, fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KartuLanjutkan extends StatelessWidget {
  const _KartuLanjutkan({required this.bacaan, required this.onTap});
  final BacaanTerakhir bacaan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: WarnaSalaf.emas.withValues(alpha: 0.18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: WarnaSalaf.emas),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.auto_stories, size: 36, color: warnaAksen(context)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Lanjutkan bacaan',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    TeksArab(
                      bacaan.kitab.judulAr,
                      style: TextStyle(
                        fontSize: 22,
                        color: warnaAksen(context),
                      ),
                    ),
                    TeksArab(
                      bacaan.bab.judul,
                      style: const TextStyle(fontSize: 18),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pintu ke halaman "Tanda & Catatan".
class _KartuTanda extends StatelessWidget {
  const _KartuTanda({required this.jumlah, required this.onTap});
  final int jumlah;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      key: const Key('buka-tanda'),
      color: warnaKartu(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: WarnaSalaf.emas.withValues(alpha: 0.6)),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onTap: onTap,
        leading: Icon(Icons.bookmarks_outlined, color: warnaAksen(context)),
        title: const Text(
          'Tanda & Catatan',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          jumlah > 0
              ? '$jumlah paragraf tersimpan'
              : 'Tekan lama paragraf saat membaca untuk menandai',
        ),
        trailing: const Icon(Icons.chevron_right),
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
      color: warnaKartu(context),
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
                  style: TextStyle(fontSize: 24, color: warnaAksen(context)),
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
                    color: ada ? WarnaSalaf.emas : warnaRedup(context),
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
