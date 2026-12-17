import 'package:material_ui/material_ui.dart';

import 'arab_normal.dart';
import 'tema.dart';

/// Font untuk teks Arab (SIL OFL, lihat assets/fonts/Amiri-OFL.txt).
const fontArab = 'Amiri';

/// Teks Arab: selalu kanan-ke-kiri, rata kanan, dengan font Amiri.
class TeksArab extends StatelessWidget {
  const TeksArab(this.teks, {super.key, this.style, this.textAlign});
  final String teks;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Text(
    teks,
    textDirection: TextDirection.rtl,
    textAlign: textAlign ?? TextAlign.right,
    style: const TextStyle(fontFamily: fontArab).merge(style),
  );
}

/// Teks Arab dengan bagian tertentu ditandai (latar emas), mis. kata yang
/// dicari. [rentang] menunjuk huruf di [teks]; bila kosong tampil biasa.
class TeksArabSorot extends StatelessWidget {
  const TeksArabSorot(
    this.teks, {
    super.key,
    required this.rentang,
    this.style,
    this.maxLines,
  });
  final String teks;
  final List<Rentang> rentang;
  final TextStyle? style;
  final int? maxLines;

  /// Warna latar kata yang ditandai.
  static final warnaSorot = WarnaSalaf.emas.withValues(alpha: 0.38);

  @override
  Widget build(BuildContext context) {
    final bagian = <TextSpan>[];
    var i = 0;
    for (final r in rentang) {
      if (r.awal > i) bagian.add(TextSpan(text: teks.substring(i, r.awal)));
      bagian.add(
        TextSpan(
          text: teks.substring(r.awal, r.akhir),
          style: TextStyle(backgroundColor: warnaSorot),
        ),
      );
      i = r.akhir;
    }
    if (i < teks.length) bagian.add(TextSpan(text: teks.substring(i)));
    return Text.rich(
      TextSpan(children: bagian),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.right,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
      style: const TextStyle(fontFamily: fontArab).merge(style),
    );
  }
}
