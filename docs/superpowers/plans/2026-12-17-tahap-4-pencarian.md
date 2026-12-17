# Tahap 4 — Pencarian teks Arab

Tujuan: mencari kata di semua kitab, tidak terpengaruh harakat, hasil ditandai,
ketuk hasil → langsung ke paragrafnya di halaman baca.

## Keputusan
- Kata kunci dinormalkan dengan `normalisasiArab` (fungsi yang sama dengan impor).
- Kata kunci dipecah per kata. Kata ≥ 3 huruf → frasa FTS5 trigram (digabung AND).
  Kata < 3 huruf → disaring dengan `instr()` (trigram tidak bisa < 3 huruf).
  Minimal harus ada satu kata ≥ 3 huruf; kalau tidak, hasil kosong + petunjuk.
- Penanda (sorot) dihitung di Dart murni (`lib/core/sorot_arab.dart`): teks asli
  berharakat dipetakan ke teks polos, kecocokan di teks polos dikembalikan ke
  rentang huruf di teks asli (harakat setelah huruf terakhir ikut ditandai).
- Cuplikan: potongan di sekitar kecocokan pertama, dipotong di batas kata, "…".
- Batas 200 hasil; bila lebih, tampil "200+ hasil, perjelas kata kunci".
- Pencarian langsung saat mengetik (tanpa jeda): FTS cepat, mudah diuji.
- Pembaca menerima `sorot` (kata polos) → kata ditandai emas di bab yang dibuka.

## Langkah
- [x] `sorot_arab.dart` + uji (rentang, harakat, varian alif, banyak kata, cuplikan)
- [x] `RepositoriKitab.cari()` + uji (harakat, potongan kata, kata pendek, tanda kutip, urutan, batas)
- [x] Widget `TeksArabSorot`
- [x] `PencarianPage` + tombol cari di Beranda
- [x] Pembaca: parameter `sorot`
- [x] Uji widget alur cari → baca
- [x] Uji data nyata, pratinjau, CLAUDE.md, README, CI hijau
