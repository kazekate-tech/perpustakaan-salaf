// Mengubah teks Wikisource (wikitext) menjadi file kitab JSON.
//
// Cara menjalankan (dari folder proyek):
//   dart run tools/wikisource_ke_json.dart data/sumber/<id>.meta.json
//
// File .meta.json berisi semua kolom kitab (kecuali "bab") ditambah bagian
// "_konversi": { "file": "...wiki", "judul_pembuka": "...", "buang_bagian": "regex",
//                 "buang_baris": [{"baris": 15, "awal": "teks awal baris", "alasan": "..."}],
//                 "isi_template": [{"template": "قرآن|9|65|1", "isi": "﴿...﴾", "asal": "..."}],
//                 "level_bab": 2,  // judul lebih dalam (=== فصل ===) jadi paragraf biasa
//                 "halaman": [{"file": "...wiki", "rev": 123, "judul": "..."}] }.
// "halaman" dipakai untuk kitab yang di Wikisource terbagi ke banyak halaman:
// file-file digabung berurutan; "judul" (bila ada) ditambahkan sebagai judul
// bab di awal halaman yang tidak punya judulnya sendiri.
// Hasilnya ditulis ke data/kitab/<id>.json.
import 'dart:convert';
import 'dart:io';

import 'package:perpustakaan_salaf/data/kitab_data.dart';

import 'src/wikisource.dart';

void main(List<String> args) {
  if (args.length != 1) {
    stderr.writeln(
      'Pakai: dart run tools/wikisource_ke_json.dart data/sumber/<id>.meta.json',
    );
    exitCode = 64;
    return;
  }
  final fileMeta = File(args[0]);
  final meta = jsonDecode(fileMeta.readAsStringSync()) as Map<String, dynamic>;
  final konversi = meta.remove('_konversi') as Map<String, dynamic>;
  final halaman = (konversi['halaman'] as List?)?.cast<Map<String, dynamic>>();
  var wiki = halaman == null
      ? File('${fileMeta.parent.path}/${konversi['file']}').readAsStringSync()
      : [
          for (final h in halaman)
            [
              if (h['judul'] != null) '== ${h['judul']} ==',
              File('${fileMeta.parent.path}/${h['file']}').readAsStringSync(),
            ].join('\n'),
        ].join('\n');
  final buang = konversi['buang_bagian'] as String?;
  final buangB = (konversi['buang_baris'] as List?) ?? const [];
  if (buangB.isNotEmpty) {
    wiki = buangBaris(wiki, {
      for (final b in buangB.cast<Map<String, dynamic>>())
        b['baris'] as int: b['awal'] as String,
    });
  }

  final hasil = uraiWikitext(
    wiki,
    judulPembuka: konversi['judul_pembuka'] as String,
    polaBuang: buang == null ? null : RegExp(buang),
    levelBab: konversi['level_bab'] as int?,
    isiTemplate: {
      for (final e
          in ((konversi['isi_template'] as List?) ?? const [])
              .cast<Map<String, dynamic>>())
        e['template'] as String: e['isi'] as String,
    },
  );
  for (final p in hasil.peringatan) {
    stderr.writeln('PERINGATAN: $p');
  }

  final kitab = {
    ...meta,
    'bab': [
      for (final b in hasil.bab) {'judul': b.judul, 'segmen': b.segmen},
    ],
  };
  try {
    KitabData.fromJson(kitab, asal: fileMeta.path); // periksa format
  } on DataKitabTidakValid catch (e) {
    stderr.writeln('GAGAL: ${e.pesan}');
    exitCode = 1;
    return;
  }
  final out = File('data/kitab/${meta['id']}.json');
  out.writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(kitab)}\n',
  );
  final jumlahSegmen = hasil.bab.fold<int>(0, (n, b) => n + b.segmen.length);
  stdout.writeln(
    'Selesai: ${hasil.bab.length} bab, $jumlahSegmen segmen → ${out.path}',
  );
}
