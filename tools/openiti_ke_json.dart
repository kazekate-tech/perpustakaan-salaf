// Mengubah teks OpenITI menjadi file kitab JSON.
//
// Cara menjalankan (dari folder proyek):
//   dart run tools/openiti_ke_json.dart data/sumber/<id>.meta.json <berkas>
//
// <berkas> = teks OpenITI yang sudah diunduh; alamatnya ada di "_konversi"
// bagian "berkas". Isinya dicocokkan dengan sidik jari "sha256", jadi berkas
// yang berubah atau salah unduh langsung ditolak.
//
// Isi "_konversi" lainnya:
//   "mulai": judul tempat teks kitab dimulai (sebelumnya = pengantar penyunting),
//   "judul_lanjutan": [70, …]  nomor bab yang judulnya bersambung ke paragraf
//                              pertama,
//   "buang_baris": {"86": "awal teks", …}  paragraf milik penyunting modern:
//                              nomor baris di berkas → awal teksnya,
//   "ejaan": {"kata": "ejaan yang dipakai"},
//   "koreksi": [{"cari": "…", "ganti": "…", "alasan": "…"}]
//                              ("\n" = batas paragraf)
// Hasilnya ditulis ke data/kitab/<id>.json.
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

import 'src/openiti.dart';
import 'src/tulis_kitab.dart';

void main(List<String> args) {
  if (args.length != 2) {
    stderr.writeln(
      'Pakai: dart run tools/openiti_ke_json.dart '
      'data/sumber/<id>.meta.json <berkas>',
    );
    exitCode = 64;
    return;
  }
  final meta =
      jsonDecode(File(args[0]).readAsStringSync()) as Map<String, dynamic>;
  final konversi = meta.remove('_konversi') as Map<String, dynamic>;
  final sumber = File(args[1]).readAsBytesSync();
  if (sha256.convert(sumber).toString() != konversi['sha256']) {
    stderr.writeln('GAGAL: ${args[1]} bukan berkas sumber yang tercatat.');
    exitCode = 1;
    return;
  }

  final hasil = uraiOpenIti(
    utf8.decode(sumber),
    mulai: konversi['mulai'] as String,
    judulLanjutan: {...?(konversi['judul_lanjutan'] as List?)?.cast<int>()},
    buangBaris: {
      for (final MapEntry(:key, :value)
          in ((konversi['buang_baris'] as Map?) ?? const {}).entries)
        int.parse(key as String): value as String,
    },
    ejaan: {...?(konversi['ejaan'] as Map?)?.cast<String, String>()},
    koreksi: [
      for (final k in (konversi['koreksi'] as List?) ?? const [])
        Koreksi(cari: k['cari'] as String, ganti: k['ganti'] as String),
    ],
  );
  for (final p in hasil.peringatan) {
    stderr.writeln('PERINGATAN: $p');
  }
  tulisKitab(meta, hasil.bab, asal: args[0]);
}
