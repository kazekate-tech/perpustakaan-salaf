import 'package:material_ui/material_ui.dart';

import '../../core/tema.dart';
import '../../core/teks_arab.dart';
import '../../data/layanan.dart';
import '../../data/repositori_kitab.dart';
import '../pembaca/pembaca_page.dart';

/// Daftar isi (bab-bab) sebuah kitab.
class DaftarIsiPage extends StatefulWidget {
  const DaftarIsiPage({super.key, required this.kitab});
  final KitabRingkas kitab;

  @override
  State<DaftarIsiPage> createState() => _DaftarIsiPageState();
}

class _DaftarIsiPageState extends State<DaftarIsiPage> {
  Future<void> _baca(int babId, {int? nomor}) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            PembacaPage(kitab: widget.kitab, babId: babId, nomor: nomor),
      ),
    );
    if (mounted) setState(() {}); // perbarui tombol "Lanjutkan membaca"
  }

  @override
  Widget build(BuildContext context) {
    final layanan = Layanan.dari(context);
    final kitab = widget.kitab;
    final bab = layanan.kitab.daftarBab(kitab.id);
    final wafat = teksWafat(kitab.wafatH, kitab.wafatM);
    final posisi = layanan.pengguna.posisi(kitab.id);
    final babLanjut = posisi == null
        ? null
        : layanan.kitab.babDenganNomor(kitab.id, posisi.nomor);
    final nomorBab = nomorTampilBab(bab);
    final nomorLanjut = babLanjut == null
        ? null
        : nomorBab[bab.indexWhere((b) => b.id == babLanjut.id)];

    return Scaffold(
      appBar: AppBar(
        title: Text(kitab.judulId, overflow: TextOverflow.ellipsis),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Container(
            color: warnaAksen(context).withValues(alpha: 0.06),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TeksArab(
                  kitab.judulAr,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 28, color: warnaAksen(context)),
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
                  style: TextStyle(color: warnaRedup(context)),
                ),
                if (babLanjut != null) ...[
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    key: const Key('lanjutkan-kitab'),
                    onPressed: () => _baca(babLanjut.id, nomor: posisi!.nomor),
                    icon: const Icon(Icons.auto_stories),
                    label: Text(
                      nomorLanjut == null
                          ? 'Lanjutkan membaca (mukadimah)'
                          : 'Lanjutkan membaca (bab $nomorLanjut)',
                    ),
                  ),
                ],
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
          for (final (i, b) in bab.indexed)
            ListTile(
              leading: CircleAvatar(
                backgroundColor: WarnaSalaf.emas.withValues(alpha: 0.2),
                foregroundColor: warnaAksen(context),
                child: nomorBab[i] == null
                    ? const Icon(Icons.menu_book, size: 20)
                    : Text('${nomorBab[i]}'),
              ),
              title: TeksArab(b.judul, style: const TextStyle(fontSize: 20)),
              subtitle: Text('${b.jumlahSegmen} paragraf'),
              onTap: () => _baca(b.id),
            ),
          const Divider(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Sumber: ${kitab.sumber}\nLisensi: ${kitab.lisensi}',
              style: TextStyle(fontSize: 12, color: warnaRedup(context)),
            ),
          ),
        ],
      ),
    );
  }
}
