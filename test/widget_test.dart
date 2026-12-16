import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:perpustakaan_salaf/data/repositori_kitab.dart';
import 'package:perpustakaan_salaf/main.dart';

import 'bantuan_uji.dart';

/// Ukuran layar seperti HP Android biasa (360 x 800).
void _layarHp(WidgetTester t) {
  t.view.physicalSize = const Size(1080, 2400);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
}

Widget _aplikasiUji() =>
    AplikasiSalaf(bukaRepositori: () async => RepositoriKitab(databaseUji()));

void main() {
  testWidgets('Beranda menampilkan nama aplikasi dan 6 kategori', (t) async {
    _layarHp(t);
    await t.pumpWidget(_aplikasiUji());
    await t.pumpAndSettle();

    expect(find.text('Perpustakaan Kitab Salaf'), findsOneWidget);
    expect(find.text('مكتبة كتب السلف'), findsOneWidget);
    for (final nama in [
      'Aqidah',
      'Hadits',
      'Fiqih',
      'Adab & Akhlak',
      'Tafsir',
      'Sirah',
    ]) {
      expect(find.text(nama), findsOneWidget);
    }
    expect(find.text('1 kitab'), findsOneWidget);
  });

  testWidgets('Beranda → Hadits → kitab → daftar bab', (t) async {
    _layarHp(t);
    await t.pumpWidget(_aplikasiUji());
    await t.pumpAndSettle();

    await t.tap(find.text('Hadits'));
    await t.pumpAndSettle();
    expect(find.text('كتاب الاختبار'), findsOneWidget);
    expect(find.text('Kitab Uji'), findsOneWidget);
    expect(find.textContaining('Penulis Uji'), findsOneWidget);
    expect(find.textContaining('w. 676 H / 1277 M'), findsOneWidget);

    await t.tap(find.text('كتاب الاختبار'));
    await t.pumpAndSettle();
    expect(find.text('الباب الأول'), findsOneWidget);
    expect(find.text('الباب الثاني'), findsOneWidget);
    expect(find.text('2 paragraf'), findsOneWidget);
    expect(find.textContaining('Data uji buatan sendiri'), findsOneWidget);
  });

  testWidgets('kategori tanpa kitab menampilkan pesan ramah', (t) async {
    _layarHp(t);
    await t.pumpWidget(_aplikasiUji());
    await t.pumpAndSettle();

    await t.tap(find.text('Fiqih'));
    await t.pumpAndSettle();
    expect(find.textContaining('Belum ada kitab'), findsOneWidget);
  });

  testWidgets('database gagal dibuka: tampil pesan kesalahan', (t) async {
    await t.pumpWidget(
      AplikasiSalaf(bukaRepositori: () async => throw Exception('rusak')),
    );
    await t.pumpAndSettle();
    expect(find.textContaining('Maaf'), findsOneWidget);
  });
}
