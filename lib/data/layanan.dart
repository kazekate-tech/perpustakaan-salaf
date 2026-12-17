/// Wadah semua data aplikasi, bisa diambil dari layar mana pun lewat
/// `Layanan.dari(context)`.
library;

import 'package:material_ui/material_ui.dart';

import 'repositori_kitab.dart';
import 'repositori_pengguna.dart';

class Layanan {
  Layanan({required this.kitab, required this.pengguna})
    : pengaturan = PengaturanBaca(pengguna);

  final RepositoriKitab kitab;
  final RepositoriPengguna pengguna;
  final PengaturanBaca pengaturan;

  static Layanan dari(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CakupanLayanan>()!.layanan;
}

/// Pengaturan baca yang langsung berlaku di layar dan otomatis tersimpan.
class PengaturanBaca extends ValueNotifier<Pengaturan> {
  PengaturanBaca(this._repo) : super(_repo.bacaPengaturan());
  final RepositoriPengguna _repo;

  void ubah(Pengaturan baru) {
    final sah = baru.sah;
    _repo.simpanPengaturan(sah);
    value = sah;
  }
}

class CakupanLayanan extends InheritedWidget {
  const CakupanLayanan({
    super.key,
    required this.layanan,
    required super.child,
  });
  final Layanan layanan;

  @override
  bool updateShouldNotify(CakupanLayanan lama) => lama.layanan != layanan;
}
