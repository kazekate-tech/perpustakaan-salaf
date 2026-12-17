import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import 'core/tema.dart';
import 'data/layanan.dart';
import 'data/penyiap_database.dart';
import 'data/repositori_kitab.dart';
import 'data/repositori_pengguna.dart';
import 'fitur/beranda/beranda_page.dart';
import 'fitur/tentang/tentang_page.dart';

void main() {
  daftarkanLisensiFont();
  runApp(const AplikasiSalaf(bukaLayanan: bukaLayananAsli));
}

/// Menyiapkan kitab.db (disalin dari aset bila perlu, dibuka hanya-baca)
/// dan user.db (data pengguna, bisa ditulis).
Future<Layanan> bukaLayananAsli() async {
  final folder = await getApplicationSupportDirectory();
  final fileKitab = await siapkanDatabaseKitab(
    folder: folder,
    bacaVersiAset: () => rootBundle.loadString('assets/db/kitab.versi'),
    bacaBytesAset: () async {
      final data = await rootBundle.load('assets/db/kitab.db');
      return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    },
  );
  return Layanan(
    kitab: RepositoriKitab(
      sqlite3.open(fileKitab.path, mode: OpenMode.readOnly),
    ),
    pengguna: RepositoriPengguna(sqlite3.open('${folder.path}/user.db')),
  );
}

class AplikasiSalaf extends StatefulWidget {
  const AplikasiSalaf({super.key, required this.bukaLayanan});
  final Future<Layanan> Function() bukaLayanan;

  @override
  State<AplikasiSalaf> createState() => _AplikasiSalafState();
}

class _AplikasiSalafState extends State<AplikasiSalaf> {
  late final Future<Layanan> _layanan = widget.bukaLayanan();

  MaterialApp _app({required Widget home, ThemeMode mode = ThemeMode.light}) =>
      MaterialApp(
        title: 'Perpustakaan Kitab Salaf',
        debugShowCheckedModeBanner: false,
        theme: temaTerang(),
        darkTheme: temaGelap(),
        themeMode: mode,
        home: home,
      );

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Layanan>(
      future: _layanan,
      builder: (context, snap) {
        if (snap.hasError) {
          return _app(home: _LayarGagal(pesan: '${snap.error}'));
        }
        final layanan = snap.data;
        if (layanan == null) {
          return _app(
            home: const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
          );
        }
        return CakupanLayanan(
          layanan: layanan,
          child: ValueListenableBuilder<Pengaturan>(
            valueListenable: layanan.pengaturan,
            builder: (context, atur, _) => _app(
              mode: atur.modeMalam ? ThemeMode.dark : ThemeMode.light,
              home: const BerandaPage(),
            ),
          ),
        );
      },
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
