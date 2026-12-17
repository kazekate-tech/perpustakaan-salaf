# Tahap 6 — Kitab tambahan, Tentang, ikon, kunci rilis

- [x] Al-Arba'in An-Nawawiyah (rev 500107): matan saja (`buang_bagian: "شرح"`), 42 hadits
- [x] Kitab At-Tauhid (rev 391565): buang baris 15 & 17 (dobel) lewat `buang_baris` + cek awal teks
- [x] Pemeriksaan jumlah kata sumber vs hasil, dicatat di SUMBER.md
- [x] Halaman Tentang (sumber/lisensi tiap kitab, font, `showLicensePage` + OFL terdaftar)
- [x] Ikon: dibuat lewat `test_pratinjau/ikon_test.dart` → `tools/buat_ikon.py` (biasa + adaptif)
- [x] Kunci rilis: Gradle baca `KUNCI_RILIS_FILE`/`KUNCI_RILIS_SANDI`; workflow mengisi dari Secrets;
      tanpa Secrets → kunci debug. Panduan: `docs/PANDUAN-KUNCI-RILIS.md`
- [x] Pemilik memasukkan Secrets di GitHub (langkah manual)
