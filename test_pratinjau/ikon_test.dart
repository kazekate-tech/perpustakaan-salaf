// Membuat gambar ikon aplikasi (1024 px) ke test_pratinjau/out/.
// Jalankan: flutter test --update-goldens test_pratinjau/ikon_test.dart
// lalu:     python3 tools/buat_ikon.py   (memasang ke android/app/src/main/res)
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:perpustakaan_salaf/core/tema.dart';

import 'pratinjau_test.dart' show muatFont;

/// Bintang delapan (dua persegi) emas, lingkaran hijau, tulisan «كتب».
/// [skala]: jari-jari bintang dibanding sisi gambar.
class _Ikon extends StatelessWidget {
  const _Ikon({required this.latar, required this.skala});
  final bool latar;
  final double skala;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1024,
      height: 1024,
      color: latar ? WarnaSalaf.hijauTua : const Color(0x00000000),
      child: CustomPaint(
        painter: _Bintang(skala),
        child: Center(
          child: Padding(
            padding: EdgeInsets.only(top: 1024 * skala * 0.125),
            child: Text(
              'كتب',
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontFamily: 'Amiri',
                fontWeight: FontWeight.w700,
                fontSize: 1024 * skala * 0.62,
                color: WarnaSalaf.krem,
                height: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Bintang extends CustomPainter {
  _Bintang(this.skala);
  final double skala;

  @override
  void paint(Canvas canvas, Size size) {
    final pusat = size.center(Offset.zero);
    final r = size.width * skala;
    Path persegi(double sudut) {
      final p = Path();
      for (var i = 0; i < 4; i++) {
        final a = sudut + i * pi / 2;
        final titik = pusat + Offset(cos(a), sin(a)) * r;
        i == 0 ? p.moveTo(titik.dx, titik.dy) : p.lineTo(titik.dx, titik.dy);
      }
      return p..close();
    }

    final emas = Paint()..color = WarnaSalaf.emas;
    canvas
      ..drawPath(persegi(0), emas)
      ..drawPath(persegi(pi / 4), emas);
    canvas.drawCircle(pusat, r * 0.74, Paint()..color = WarnaSalaf.hijauTua);
    canvas.drawCircle(
      pusat,
      r * 0.66,
      Paint()
        ..color = WarnaSalaf.emas
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.025,
    );
  }

  @override
  bool shouldRepaint(_Bintang old) => old.skala != skala;
}

void main() {
  testWidgets('ikon', (t) async {
    await t.runAsync(
      () => muatFont('Amiri', [
        'assets/fonts/Amiri-Regular.ttf',
        'assets/fonts/Amiri-Bold.ttf',
      ]),
    );
    t.view.physicalSize = const Size(1024, 1024);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    for (final (nama, latar, skala) in [
      ('ikon-penuh', true, 0.42), // ikon biasa (Android lama)
      ('ikon-depan', false, 0.29), // lapisan depan ikon adaptif (zona aman)
    ]) {
      await t.pumpWidget(
        RepaintBoundary(
          child: _Ikon(latar: latar, skala: skala),
        ),
      );
      await expectLater(
        find.byType(RepaintBoundary).first,
        matchesGoldenFile('out/$nama.png'),
      );
    }
  });
}
