import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/arab_normal.dart';
import '../../core/ornamen.dart';
import '../../core/tema.dart';
import '../../core/teks_arab.dart';
import '../../data/layanan.dart';
import '../../data/repositori_kitab.dart';
import '../../data/repositori_pengguna.dart';
import '../tanda/kotak_catatan.dart';
import 'aksi_paragraf.dart';
import 'lembar_pengaturan.dart';

/// Halaman pembaca: satu bab per layar, bisa pindah bab.
/// Posisi baca (nomor paragraf teratas yang terlihat) disimpan otomatis.
class PembacaPage extends StatefulWidget {
  const PembacaPage({
    super.key,
    required this.kitab,
    required this.babId,
    this.nomor,
    this.sorot = const [],
  });

  final KitabRingkas kitab;
  final int babId;

  /// Paragraf yang dituju saat dibuka (untuk "lanjutkan bacaan").
  final int? nomor;

  /// Kata (sudah dinormalkan) yang ditandai di bab yang dibuka,
  /// mis. dari halaman pencarian.
  final List<String> sorot;

  @override
  State<PembacaPage> createState() => _PembacaPageState();
}

class _PembacaPageState extends State<PembacaPage> {
  final _gulir = ScrollController();
  final _kunci = <int, GlobalKey>{};
  late List<Bab> _semuaBab;
  late List<int?> _nomorBab;
  late int _indeks;
  late List<Segmen> _segmen;
  late List<String> _sorot = widget.sorot;
  Set<int> _bookmark = const {};
  Map<int, String> _catatan = const {};
  bool _siap = false;

  Layanan get _layanan => Layanan.dari(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_siap) return;
    _siap = true;
    _semuaBab = _layanan.kitab.daftarBab(widget.kitab.id);
    _nomorBab = nomorTampilBab(_semuaBab);
    _indeks = _semuaBab.indexWhere((b) => b.id == widget.babId);
    if (_indeks < 0) _indeks = 0;
    _muatTanda();
    _muatBab(tuju: widget.nomor);
  }

  @override
  void dispose() {
    _gulir.dispose();
    super.dispose();
  }

  void _muatBab({int? tuju}) {
    _segmen = _semuaBab.isEmpty
        ? const []
        : _layanan.kitab.segmenBab(_semuaBab[_indeks].id);
    _kunci
      ..clear()
      ..addAll({for (final s in _segmen) s.nomor: GlobalKey()});
    final awal = (tuju != null && _kunci.containsKey(tuju))
        ? tuju
        : _segmen.firstOrNull?.nomor;
    if (awal != null) _layanan.pengguna.simpanPosisi(widget.kitab.id, awal);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_gulir.hasClients) return;
      final konteks = _kunci[awal]?.currentContext;
      if (tuju != null && konteks != null && awal != _segmen.first.nomor) {
        Scrollable.ensureVisible(konteks);
      } else {
        _gulir.jumpTo(0);
      }
    });
  }

  void _muatTanda() {
    _bookmark = _layanan.pengguna.bookmarkKitab(widget.kitab.id);
    _catatan = _layanan.pengguna.catatanKitab(widget.kitab.id);
  }

  void _kabari(String pesan) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(pesan)));
  }

  Future<void> _aksi(Segmen s) async {
    final aksi = await pilihAksiParagraf(
      context,
      teks: s.teks,
      bertanda: _bookmark.contains(s.nomor),
      bercatatan: _catatan.containsKey(s.nomor),
    );
    if (!mounted || aksi == null) return;
    switch (aksi) {
      case AksiParagraf.bookmark:
        final pasang = !_bookmark.contains(s.nomor);
        _layanan.pengguna.aturBookmark(widget.kitab.id, s.nomor, pasang);
        setState(_muatTanda);
        _kabari(pasang ? 'Paragraf ditandai' : 'Tanda dihapus');
      case AksiParagraf.catatan:
        await _ubahCatatan(s.nomor);
      case AksiParagraf.salin:
        await Clipboard.setData(ClipboardData(text: s.teks));
        if (mounted) _kabari('Teks disalin');
    }
  }

  Future<void> _ubahCatatan(int nomor) async {
    final hasil = await dialogCatatan(context, awal: _catatan[nomor]);
    if (!mounted || hasil == null) return;
    _layanan.pengguna.simpanCatatan(widget.kitab.id, nomor, hasil);
    setState(_muatTanda);
    _kabari(hasil.trim().isEmpty ? 'Catatan dihapus' : 'Catatan disimpan');
  }

  /// "Bab 70 dari 372", atau "Mukadimah" untuk bab tanpa nomor.
  String get _letakBab {
    final nomor = _nomorBab.elementAtOrNull(_indeks);
    return nomor == null
        ? 'Mukadimah'
        : 'Bab $nomor dari ${_nomorBab.whereType<int>().length}';
  }

  void _pindahBab(int arah) {
    setState(() {
      _indeks += arah;
      _sorot = const [];
      _muatBab();
    });
  }

  /// Simpan nomor paragraf teratas yang masih terlihat.
  void _simpanPosisiGulir() {
    for (final s in _segmen) {
      final ro = _kunci[s.nomor]?.currentContext?.findRenderObject();
      if (ro is! RenderBox || !ro.attached) continue;
      final atas = RenderAbstractViewport.of(ro)
          .getOffsetToReveal(ro, 0)
          .offset;
      if (atas + ro.size.height > _gulir.offset + 1) {
        _layanan.pengguna.simpanPosisi(widget.kitab.id, s.nomor);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bab = _semuaBab.isEmpty ? null : _semuaBab[_indeks];
    return ValueListenableBuilder<Pengaturan>(
      valueListenable: _layanan.pengaturan,
      builder: (context, atur, _) {
        final gaya = TextStyle(
          fontFamily: atur.font,
          fontSize: atur.ukuranHuruf,
          height: 1.9,
        );
        return Scaffold(
          appBar: AppBar(
            title: Text(widget.kitab.judulId, overflow: TextOverflow.ellipsis),
            actions: [
              IconButton(
                key: const Key('tombol-pengaturan'),
                tooltip: 'Tampilan bacaan',
                icon: const Icon(Icons.text_fields),
                onPressed: () => tampilkanLembarPengaturan(context),
              ),
            ],
          ),
          body: NotificationListener<ScrollEndNotification>(
            onNotification: (_) {
              _simpanPosisiGulir();
              return false;
            },
            child: SingleChildScrollView(
              controller: _gulir,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (bab != null)
                    TeksArab(
                      bab.judul,
                      textAlign: TextAlign.center,
                      style: gaya.copyWith(
                        fontSize: atur.ukuranHuruf * 1.15,
                        fontWeight: FontWeight.w700,
                        color: warnaAksen(context),
                      ),
                    ),
                  const SizedBox(height: 8),
                  const PitaOrnamen(tinggi: 18),
                  const SizedBox(height: 16),
                  for (final s in _segmen)
                    Padding(
                      key: _kunci[s.nomor],
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _Paragraf(
                        segmen: s,
                        gaya: gaya,
                        rentang: _sorot.isEmpty
                            ? const []
                            : cariRentang(s.teks, _sorot),
                        bertanda: _bookmark.contains(s.nomor),
                        catatan: _catatan[s.nomor],
                        onTekanLama: () => _aksi(s),
                        onUbahCatatan: () => _ubahCatatan(s.nomor),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    'Tekan lama sebuah paragraf untuk menandai, '
                    'menulis catatan, atau menyalin.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: warnaRedup(context)),
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  // Flexible + FittedBox: tidak meluber walau huruf HP besar.
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: TextButton.icon(
                        key: const Key('bab-sebelumnya'),
                        onPressed: _indeks > 0 ? () => _pindahBab(-1) : null,
                        icon: const Icon(Icons.chevron_left),
                        label: const Text('Sebelumnya'),
                      ),
                    ),
                  ),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _letakBab,
                        style: TextStyle(color: warnaRedup(context)),
                      ),
                    ),
                  ),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: TextButton.icon(
                        key: const Key('bab-berikutnya'),
                        onPressed: _indeks < _semuaBab.length - 1
                            ? () => _pindahBab(1)
                            : null,
                        iconAlignment: IconAlignment.end,
                        icon: const Icon(Icons.chevron_right),
                        label: const Text('Berikutnya'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Satu paragraf: teks, garis emas bila ditandai, catatan di bawahnya.
class _Paragraf extends StatelessWidget {
  const _Paragraf({
    required this.segmen,
    required this.gaya,
    required this.rentang,
    required this.bertanda,
    required this.catatan,
    required this.onTekanLama,
    required this.onUbahCatatan,
  });

  final Segmen segmen;
  final TextStyle gaya;
  final List<Rentang> rentang;
  final bool bertanda;
  final String? catatan;
  final VoidCallback onTekanLama;
  final VoidCallback onUbahCatatan;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: Key('paragraf-${segmen.nomor}'),
      behavior: HitTestBehavior.opaque,
      onLongPress: onTekanLama,
      child: Container(
        key: bertanda ? Key('garis-tanda-${segmen.nomor}') : null,
        padding: bertanda ? const EdgeInsets.only(right: 12) : null,
        decoration: bertanda
            ? const BoxDecoration(
                border: Border(
                  right: BorderSide(color: WarnaSalaf.emas, width: 4),
                ),
              )
            : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TeksArabSorot(segmen.teks, rentang: rentang, style: gaya),
            if (catatan != null) ...[
              const SizedBox(height: 6),
              KotakCatatan(
                catatan!,
                key: Key('catatan-${segmen.nomor}'),
                onTap: onUbahCatatan,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
