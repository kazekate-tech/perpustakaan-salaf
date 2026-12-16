import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'tema.dart';

/// Pita ornamen geometris: deretan bintang delapan (dua persegi bertumpuk).
/// Tanpa gambar makhluk bernyawa.
class PitaOrnamen extends StatelessWidget {
  const PitaOrnamen({
    super.key,
    this.tinggi = 28,
    this.warna = WarnaSalaf.emas,
  });
  final double tinggi;
  final Color warna;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: tinggi,
    width: double.infinity,
    child: CustomPaint(painter: _PelukisBintang(warna)),
  );
}

class _PelukisBintang extends CustomPainter {
  _PelukisBintang(this.warna);
  final Color warna;

  @override
  void paint(Canvas canvas, Size size) {
    final kuas = Paint()
      ..color = warna
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final r = size.height / 2 * 0.8;
    final jarak = size.height * 1.1;
    final jumlah = (size.width / jarak).floor();
    final mulai = (size.width - (jumlah - 1) * jarak) / 2;
    for (var i = 0; i < jumlah; i++) {
      final pusat = Offset(mulai + i * jarak, size.height / 2);
      for (final sudut in [0.0, math.pi / 4]) {
        final jalur = Path();
        for (var k = 0; k < 4; k++) {
          final a = sudut + k * math.pi / 2;
          final titik = pusat + Offset(math.cos(a), math.sin(a)) * r;
          k == 0
              ? jalur.moveTo(titik.dx, titik.dy)
              : jalur.lineTo(titik.dx, titik.dy);
        }
        jalur.close();
        canvas.drawPath(jalur, kuas);
      }
      canvas.drawCircle(pusat, r * 0.25, kuas);
    }
  }

  @override
  bool shouldRepaint(_PelukisBintang lama) => lama.warna != warna;
}
