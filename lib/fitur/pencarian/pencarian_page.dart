import 'package:material_ui/material_ui.dart';

import '../../core/arab_normal.dart';
import '../../core/tema.dart';
import '../../core/teks_arab.dart';
import '../../data/layanan.dart';
import '../../data/repositori_kitab.dart';
import '../pembaca/pembaca_page.dart';

/// Pencarian teks Arab di semua kitab. Hasil muncul langsung saat mengetik.
class PencarianPage extends StatefulWidget {
  const PencarianPage({super.key});

  @override
  State<PencarianPage> createState() => _PencarianPageState();
}

class _PencarianPageState extends State<PencarianPage> {
  final _kolom = TextEditingController();
  HasilPencarian _hasil = HasilPencarian.kosong;

  @override
  void dispose() {
    _kolom.dispose();
    super.dispose();
  }

  void _cari(String kueri) {
    setState(() => _hasil = Layanan.dari(context).kitab.cari(kueri));
  }

  void _hapus() {
    _kolom.clear();
    _cari('');
  }

  void _buka(HasilCari h) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PembacaPage(
          kitab: h.kitab,
          babId: h.babId,
          nomor: h.nomor,
          sorot: _hasil.kata,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cari di semua kitab')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              key: const Key('kolom-cari'),
              controller: _kolom,
              autofocus: true,
              onChanged: _cari,
              textDirection: TextDirection.rtl,
              textInputAction: TextInputAction.search,
              style: const TextStyle(fontFamily: fontArab, fontSize: 22),
              decoration: InputDecoration(
                hintText: 'اكتب كلمة للبحث',
                hintTextDirection: TextDirection.rtl,
                hintStyle: const TextStyle(fontFamily: fontArab),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _kolom.text.isEmpty
                    ? null
                    : IconButton(
                        key: const Key('hapus-kata'),
                        tooltip: 'Hapus',
                        icon: const Icon(Icons.close),
                        onPressed: _hapus,
                      ),
                filled: true,
                fillColor: warnaKartu(context),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: WarnaSalaf.emas),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: WarnaSalaf.emas.withValues(alpha: 0.6),
                  ),
                ),
              ),
            ),
          ),
          Expanded(child: _isi(context)),
        ],
      ),
    );
  }

  Widget _isi(BuildContext context) {
    if (_kolom.text.trim().isEmpty) {
      return const _Pesan(
        ikon: Icons.manage_search,
        teks:
            'Ketik kata Arab yang ingin dicari.\n'
            'Boleh dengan harakat atau tanpa harakat — hasilnya sama.\n'
            'Potongan kata juga bisa (minimal 3 huruf).',
      );
    }
    if (_hasil.terlaluPendek) {
      return const _Pesan(
        ikon: Icons.keyboard,
        teks: 'Ketik minimal 3 huruf Arab.',
      );
    }
    if (_hasil.hasil.isEmpty) {
      return const _Pesan(
        ikon: Icons.search_off,
        teks:
            'Tidak ditemukan.\n'
            'Coba kata lain, atau potongan kata yang lebih pendek.',
      );
    }
    final jumlah = _hasil.hasil.length;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: jumlah + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        if (i == 0) {
          return Text(
            _hasil.terpotong
                ? 'Lebih dari $jumlah hasil — perjelas kata kuncinya.'
                : '$jumlah hasil',
            key: const Key('jumlah-hasil'),
            style: TextStyle(color: warnaRedup(context)),
          );
        }
        return _KartuHasil(
          hasil: _hasil.hasil[i - 1],
          kata: _hasil.kata,
          onTap: () => _buka(_hasil.hasil[i - 1]),
        );
      },
    );
  }
}

class _KartuHasil extends StatelessWidget {
  const _KartuHasil({
    required this.hasil,
    required this.kata,
    required this.onTap,
  });
  final HasilCari hasil;
  final List<String> kata;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = buatCuplikan(hasil.teks, cariRentang(hasil.teks, kata));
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
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TeksArab(
                '${hasil.kitab.judulAr} • ${hasil.babJudul}',
                style: TextStyle(fontSize: 16, color: warnaAksen(context)),
              ),
              const SizedBox(height: 6),
              TeksArabSorot(
                c.teks,
                rentang: c.rentang,
                maxLines: 5,
                style: const TextStyle(fontSize: 20, height: 1.7),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pesan extends StatelessWidget {
  const _Pesan({required this.ikon, required this.teks});
  final IconData ikon;
  final String teks;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(ikon, size: 56, color: WarnaSalaf.emas),
          const SizedBox(height: 16),
          Text(
            teks,
            textAlign: TextAlign.center,
            style: TextStyle(color: warnaRedup(context), height: 1.5),
          ),
        ],
      ),
    );
  }
}
