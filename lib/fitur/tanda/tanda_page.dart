import 'package:material_ui/material_ui.dart';

import '../../core/tema.dart';
import '../../core/teks_arab.dart';
import '../../data/layanan.dart';
import '../../data/repositori_kitab.dart';
import '../../data/repositori_pengguna.dart';
import '../pembaca/pembaca_page.dart';
import 'kotak_catatan.dart';

/// Daftar semua paragraf yang ditandai dan/atau diberi catatan.
class TandaPage extends StatefulWidget {
  const TandaPage({super.key});

  @override
  State<TandaPage> createState() => _TandaPageState();
}

class _TandaPageState extends State<TandaPage> {
  Future<void> _buka(KitabRingkas kitab, Bab bab, int nomor) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PembacaPage(kitab: kitab, babId: bab.id, nomor: nomor),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _hapus(TandaPengguna t) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus dari daftar?'),
        content: const Text(
          'Tanda dan catatan untuk paragraf ini akan dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            key: const Key('konfirmasi-hapus'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true || !mounted) return;
    setState(
      () => Layanan.dari(context).pengguna.hapusTanda(t.kitabId, t.nomor),
    );
  }

  @override
  Widget build(BuildContext context) {
    final layanan = Layanan.dari(context);
    final semua = layanan.pengguna.semuaTanda();
    return Scaffold(
      appBar: AppBar(title: const Text('Tanda & Catatan')),
      body: semua.isEmpty
          ? Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    const Icon(
                      Icons.bookmarks_outlined,
                      size: 56,
                      color: WarnaSalaf.emas,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Belum ada tanda atau catatan.\n'
                      'Saat membaca, tekan lama sebuah paragraf untuk '
                      'menandai atau menulis catatan.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: warnaRedup(context), height: 1.5),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: semua.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final t = semua[i];
                final kitab = layanan.kitab.kitab(t.kitabId);
                final bab = layanan.kitab.babDenganNomor(t.kitabId, t.nomor);
                final seg = layanan.kitab.segmen(t.kitabId, t.nomor);
                final ada = kitab != null && bab != null && seg != null;
                return _KartuTanda(
                  key: Key('tanda-${t.kitabId}-${t.nomor}'),
                  tanda: t,
                  judul: ada ? '${kitab.judulAr} • ${bab.judul}' : null,
                  teks: seg?.teks,
                  onTap: ada ? () => _buka(kitab, bab, t.nomor) : null,
                  onHapus: () => _hapus(t),
                );
              },
            ),
    );
  }
}

class _KartuTanda extends StatelessWidget {
  const _KartuTanda({
    super.key,
    required this.tanda,
    required this.judul,
    required this.teks,
    required this.onTap,
    required this.onHapus,
  });

  final TandaPengguna tanda;

  /// null bila paragrafnya sudah tidak ada di kitab.db.
  final String? judul;
  final String? teks;
  final VoidCallback? onTap;
  final VoidCallback onHapus;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: warnaKartu(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: WarnaSalaf.emas.withValues(alpha: 0.5)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton(
                    key: Key('hapus-tanda-${tanda.kitabId}-${tanda.nomor}'),
                    tooltip: 'Hapus',
                    icon: Icon(
                      Icons.delete_outline,
                      color: warnaRedup(context),
                    ),
                    onPressed: onHapus,
                  ),
                  Expanded(
                    child: judul == null
                        ? Text(
                            'Paragraf ini sudah tidak ada '
                            '(kitab mungkin diperbarui).',
                            style: TextStyle(color: warnaRedup(context)),
                          )
                        : TeksArab(
                            judul!,
                            style: TextStyle(
                              fontSize: 16,
                              color: warnaAksen(context),
                            ),
                          ),
                  ),
                  if (tanda.bookmark) ...[
                    const SizedBox(width: 8),
                    const Icon(Icons.bookmark, color: WarnaSalaf.emas),
                  ],
                ],
              ),
              if (teks != null)
                Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: TeksArabSorot(
                    teks!,
                    rentang: const [],
                    maxLines: 3,
                    style: const TextStyle(fontSize: 19, height: 1.7),
                  ),
                ),
              if (tanda.catatan != null) ...[
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: KotakCatatan(tanda.catatan!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
