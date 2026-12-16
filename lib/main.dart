import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import 'core/tema.dart';
import 'data/penyiap_database.dart';
import 'data/repositori_kitab.dart';
import 'fitur/beranda/beranda_page.dart';

void main() {
  runApp(const AplikasiSalaf(bukaRepositori: bukaRepositoriAsli));
}

/// Menyalin kitab.db dari aset (bila perlu) lalu membukanya hanya-baca.
Future<RepositoriKitab> bukaRepositoriAsli() async {
  final folder = await getApplicationSupportDirectory();
  final file = await siapkanDatabaseKitab(
    folder: folder,
    bacaVersiAset: () => rootBundle.loadString('assets/db/kitab.versi'),
    bacaBytesAset: () async {
      final data = await rootBundle.load('assets/db/kitab.db');
      return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    },
  );
  return RepositoriKitab(sqlite3.open(file.path, mode: OpenMode.readOnly));
}

class AplikasiSalaf extends StatefulWidget {
  const AplikasiSalaf({super.key, required this.bukaRepositori});
  final Future<RepositoriKitab> Function() bukaRepositori;

  @override
  State<AplikasiSalaf> createState() => _AplikasiSalafState();
}

class _AplikasiSalafState extends State<AplikasiSalaf> {
  late final Future<RepositoriKitab> _repo = widget.bukaRepositori();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Perpustakaan Kitab Salaf',
      debugShowCheckedModeBanner: false,
      theme: temaTerang(),
      darkTheme: temaGelap(),
      themeMode: ThemeMode.light,
      home: FutureBuilder<RepositoriKitab>(
        future: _repo,
        builder: (context, snap) {
          if (snap.hasError) return _LayarGagal(pesan: '${snap.error}');
          if (!snap.hasData) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return BerandaPage(repo: snap.data!);
        },
      ),
    );
  }
}

class _LayarGagal extends StatelessWidget {
  const _LayarGagal({required this.pesan});
  final String pesan;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          'Maaf, data kitab tidak bisa dibuka.\n'
          'Coba tutup lalu buka lagi aplikasinya.\n\n($pesan)',
          textAlign: TextAlign.center,
        ),
      ),
    ),
  );
}
