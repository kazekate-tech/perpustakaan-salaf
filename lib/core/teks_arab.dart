import 'package:material_ui/material_ui.dart';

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
