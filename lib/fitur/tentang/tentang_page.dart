import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ornamen.dart';
import '../../core/tema.dart';
import '../../core/teks_arab.dart';
import '../../data/layanan.dart';
import '../../data/repositori_kitab.dart';

/// Harus sama dengan `version` di pubspec.yaml (dicek oleh pengujian).
const versiAplikasi = '1.0.0';

/// Teks lisensi font (SIL OFL) ikut tampil di halaman lisensi bawaan Flutter,
/// bersama lisensi paket-paket yang dipakai.
void daftarkanLisensiFont() {
  LicenseRegistry.addLicense(() async* {
    for (final (nama, file) in [
      ('Amiri', 'assets/fonts/Amiri-OFL.txt'),
      ('Scheherazade New', 'assets/fonts/ScheherazadeNew-OFL.txt'),
    ]) {
      yield LicenseEntryWithLineBreaks([
        'Font $nama',
      ], await rootBundle.loadString(file));
    }
  });
}

/// Halaman "Tentang": niat aplikasi, sumber & lisensi tiap kitab dan font.
class TentangPage extends StatelessWidget {
  const TentangPage({super.key});

  @override
  Widget build(BuildContext context) {
    final semua = Layanan.dari(context).kitab.semuaKitab();
    final redup = TextStyle(color: warnaRedup(context), height: 1.5);
    return Scaffold(
      appBar: AppBar(title: const Text('Tentang aplikasi')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TeksArab(
            'مكتبة كتب السلف',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 32, color: warnaAksen(context)),
          ),
          const Text(
            'Perpustakaan Kitab Salaf',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          Text(
            'Versi $versiAplikasi',
            textAlign: TextAlign.center,
            style: redup,
          ),
          const SizedBox(height: 12),
          const PitaOrnamen(tinggi: 20),
          const SizedBox(height: 12),
          const Text(
            'Aplikasi ini gratis, tanpa iklan, dan tidak untuk dijual — '
            'diniatkan sebagai amal. Semua kitab bisa dibaca tanpa internet, '
            'dan tanda serta catatan Anda hanya tersimpan di HP ini.',
            textAlign: TextAlign.center,
            style: TextStyle(height: 1.5),
          ),
          const _Judul('Sumber kitab'),
          for (final k in semua) _KartuSumber(kitab: k),
          const _Judul('Lisensi teks'),
          SelectableText(
            'Teks kitab diambil dari dua sumber (sumber tiap kitab tertulis '
            'pada kartu di atas):\n'
            '• Wikisource Arab (ar.wikisource.org), berlisensi Creative '
            'Commons Attribution-ShareAlike 4.0 (CC BY-SA 4.0): '
            'https://creativecommons.org/licenses/by-sa/4.0/\n'
            '• OpenITI (github.com/OpenITI), berlisensi Creative Commons '
            'Attribution-NonCommercial-ShareAlike 4.0 (CC BY-NC-SA 4.0), '
            'hanya untuk pemakaian non-komersial: '
            'https://creativecommons.org/licenses/by-nc-sa/4.0/\n'
            'Matan kitab karya ulama yang wafat berabad-abad lalu adalah milik '
            'umum (domain publik). Perubahan yang kami lakukan dicatat pada '
            'lisensi tiap kitab di atas.',
            style: redup,
          ),
          const _Judul('Huruf (font)'),
          Text(
            '• Amiri — © The Amiri Project Authors\n'
            '• Scheherazade New — © SIL Global ("Scheherazade" dan "SIL" '
            'adalah nama yang dilindungi)\n'
            'Keduanya berlisensi SIL Open Font License 1.1.',
            style: redup,
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            key: const Key('lisensi-lengkap'),
            icon: const Icon(Icons.description_outlined),
            label: const Text('Teks lisensi lengkap (font & perangkat lunak)'),
            onPressed: () => showLicensePage(
              context: context,
              applicationName: 'Kitab Salaf',
              applicationVersion: versiAplikasi,
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _Judul extends StatelessWidget {
  const _Judul(this.teks);
  final String teks;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 8),
    child: Text(
      teks,
      style: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: warnaAksen(context),
      ),
    ),
  );
}

class _KartuSumber extends StatelessWidget {
  const _KartuSumber({required this.kitab});
  final KitabRingkas kitab;

  @override
  Widget build(BuildContext context) {
    final redup = TextStyle(
      color: warnaRedup(context),
      fontSize: 13,
      height: 1.45,
    );
    return Card(
      key: Key('sumber-${kitab.id}'),
      color: warnaKartu(context),
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: WarnaSalaf.emas.withValues(alpha: 0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TeksArab(
              kitab.judulAr,
              style: TextStyle(fontSize: 20, color: warnaAksen(context)),
            ),
            Text(
              '${kitab.judulId} — ${kitab.penulisId}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            SelectableText('Sumber: ${kitab.sumber}', style: redup),
            const SizedBox(height: 4),
            SelectableText('Lisensi: ${kitab.lisensi}', style: redup),
          ],
        ),
      ),
    );
  }
}
