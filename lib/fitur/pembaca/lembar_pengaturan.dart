import 'package:material_ui/material_ui.dart';

import '../../core/teks_arab.dart';
import '../../data/layanan.dart';
import '../../data/repositori_pengguna.dart';

/// Lembar dari bawah layar: ukuran huruf, font, dan mode malam.
///
/// Setiap tombol mengubah `pengaturan.value` (nilai TERBARU), bukan `atur`
/// dari builder, supaya ketukan cepat berturut-turut tidak saling menimpa.
Future<void> tampilkanLembarPengaturan(BuildContext context) {
  final pengaturan = Layanan.dari(context).pengaturan;
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => ValueListenableBuilder<Pengaturan>(
      valueListenable: pengaturan,
      builder: (context, atur, _) => SafeArea(
        // Bisa digeser bila isinya tidak muat (mis. huruf sangat besar).
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Tampilan bacaan',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                TeksArab(
                  'بسم الله الرحمن الرحيم',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: atur.font,
                    fontSize: atur.ukuranHuruf,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Expanded(child: Text('Ukuran huruf')),
                    IconButton.outlined(
                      key: const Key('kecilkan-huruf'),
                      tooltip: 'Kecilkan',
                      onPressed: atur.ukuranHuruf > ukuranHurufMin
                          ? () => pengaturan.ubah(
                              pengaturan.value.salin(
                                ukuranHuruf: pengaturan.value.ukuranHuruf - 2,
                              ),
                            )
                          : null,
                      icon: const Icon(Icons.remove),
                    ),
                    SizedBox(
                      width: 48,
                      child: Text(
                        atur.ukuranHuruf.round().toString(),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    IconButton.outlined(
                      key: const Key('perbesar-huruf'),
                      tooltip: 'Perbesar',
                      onPressed: atur.ukuranHuruf < ukuranHurufMaks
                          ? () => pengaturan.ubah(
                              pengaturan.value.salin(
                                ukuranHuruf: pengaturan.value.ukuranHuruf + 2,
                              ),
                            )
                          : null,
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text('Font'),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final f in pilihanFont)
                      ChoiceChip(
                        key: Key('font-$f'),
                        label: Text(f),
                        selected: atur.font == f,
                        onSelected: (_) =>
                            pengaturan.ubah(pengaturan.value.salin(font: f)),
                      ),
                  ],
                ),
                SwitchListTile(
                  key: const Key('saklar-malam'),
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Mode malam'),
                  value: atur.modeMalam,
                  onChanged: (v) =>
                      pengaturan.ubah(pengaturan.value.salin(modeMalam: v)),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
