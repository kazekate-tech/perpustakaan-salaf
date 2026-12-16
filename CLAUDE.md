# CLAUDE.md — Perpustakaan Kitab Salaf

Panduan untuk Claude (dan siapa pun) yang melanjutkan proyek ini.

## Ringkasan proyek

Aplikasi Android (Flutter) berisi kitab-kitab ulama salaf, bisa dibaca 100% offline.
**Selalu gratis dan non-komersial** (diniatkan sebagai amal). Desain lengkap:
`docs/superpowers/specs/2026-12-16-perpustakaan-salaf-design.md`.

## Tentang pemilik proyek (cara bekerja)

- Bukan programmer ahli. **Selalu jelaskan dalam Bahasa Indonesia yang sederhana**, langkah demi langkah.
- Saat ini bekerja **dari HP** (PC rusak). Semua build lewat GitHub Actions; APK diunduh dari tab Actions.
- Nanti lanjut di PC Windows (AMD Athlon 3000G, RAM 8GB): emulator berat, uji di HP lewat USB.
- Kerjakan **bertahap**. Tiap tahap harus selesai dan bisa diuji (APK) sebelum lanjut. Minta persetujuan sebelum tahap baru.
- Perbarui bagian **Status terkini** di file ini setiap akhir tahap.

## Keputusan penting

| Keputusan | Alasan |
|---|---|
| Flutter 3.50.3, Android saja | Permintaan pemilik; versi dikunci di workflow CI |
| Material lewat paket `material_ui` | Bawaan template Flutter 3.50 (import `package:material_ui/material_ui.dart`) |
| Paket `sqlite3` versi 3.x (bukan `sqflite`; `sqlite3_flutter_libs` sudah pensiun) | Membawa SQLite sendiri (3.54) lengkap dengan FTS5; SQLite bawaan HP tidak dijamin punya FTS5 |
| FTS5 dengan tokenizer **trigram** | Potongan kata ketemu ("نيات" → "بالنيات"); kata kunci minimal 3 huruf untuk pakai indeks |
| user.db merujuk segmen lewat (kitab_id, nomor), bukan segmen.id | Bookmark tetap cocok walaupun kitab.db dibuat ulang |
| `assets/db/kitab.db` tidak disimpan di git; dibuat oleh `dart run tools/build_db.dart` (juga otomatis di CI) | Menghindari file biner basi |
| Dua database: `kitab.db` (aset, hanya dibaca) & `user.db` (data pengguna) | Memperbarui kitab tidak menghapus bookmark/catatan |
| Teks punya `teks_asli` + `teks_polos` (tanpa harakat, huruf diseragamkan) | Pencarian tidak terpengaruh harakat |
| Skrip impor JSON → SQLite ditulis dalam Dart | Fungsi penyeragam teks dipakai bersama aplikasi & skrip |
| Font Amiri (SIL OFL) dipasang sejak Tahap 2; semua teks Arab lewat widget `TeksArab` (RTL + Amiri). Scheherazade New menyusul di Tahap 3 | Bebas lisensi, jelas untuk teks Arab |
| kitab.db disalin dari aset ke folder aplikasi hanya bila `assets/db/kitab.versi` (SHA1, dibuat build_db) berubah | Cepat saat dibuka; otomatis diperbarui saat APK baru dipasang |
| Layar menerima `RepositoriKitab` lewat konstruktor (tanpa paket state management) | Sederhana; tes widget memakai database data uji (`test/bantuan_uji.dart`) |
| Pratinjau layar: `flutter test --update-goldens test_pratinjau` → PNG di `test_pratinjau/out/` | Pemilik memakai iPhone, tidak bisa memasang APK; gambar ini dikirim sebagai pratinjau |
| Aplikasi non-komersial → teks berlisensi NC boleh dipakai dengan atribusi | Jawaban pemilik: "selalu gratis" |
| Sumber teks utama: **Wikisource Arab** (CC BY-SA 4.0); OpenITI tidak dipakai | Lisensi OpenITI tidak tercantum & tak bisa diverifikasi; Wikisource jelas |
| Cara menambah kitab: simpan wikitext di `data/sumber/wikisource/`, buat `<id>.meta.json`, jalankan `tools/wikisource_ke_json.dart`, catat di SUMBER.md | Bisa diulang & diperiksa |
| Jaringan cloud: environment `perpustakaan-salaf` mengizinkan ar.wikisource.org & zenodo.org | Zenodo sendiri memblokir server cloud |
| APK rilis sementara ditandatangani kunci debug | Kunci rilis sendiri dibuat di Tahap 6 (setelah itu APK lama perlu di-uninstall sekali) |
| applicationId `org.perpustakaansalaf.perpustakaan_salaf`, label "Kitab Salaf" | — |

## Aturan konten (wajib)

- Hanya teks bebas hak cipta atau yang sumbernya jelas mengizinkan pemakaian ulang.
- **Jangan pernah mengetik teks kitab dari ingatan.** Selalu dari sumber yang tercatat.
- Catat sumber + lisensi tiap kitab dan font di `data/SUMBER.md`. Kalau ragu: tandai dan tanyakan ke pemilik.
- Tampilan tanpa gambar wajah/makhluk bernyawa; cukup ornamen geometris, kaligrafi, warna tenang
  (hijau tua `#1F4D3A`, krem `#F7F1E3`, emas `#B8955A`).

## Struktur folder

```
lib/main.dart              akar aplikasi (AplikasiSalaf)
lib/core/                  tema & warna, arab_normal.dart (penyeragam teks Arab)
lib/data/                  kitab_data.dart (format JSON + validasi), impor_kitab.dart (skema + impor)
lib/fitur/<fitur>/         satu folder per layar: beranda, daftar_kitab, daftar_isi
lib/data/repositori_kitab.dart  semua query untuk layar; penyiap_database.dart  salin aset → folder aplikasi
assets/fonts/              Amiri + teks lisensi OFL
test_pratinjau/            pembuat gambar pratinjau layar (tidak dijalankan CI)
test/                      pengujian
data/kategori.json         6 kategori
data/kitab/*.json          sumber teks kitab (satu file per kitab)
data/sumber/               teks mentah dari sumber + <id>.meta.json (bahan konversi)
data/SUMBER.md             sumber & lisensi tiap kitab/font (wajib; dicek tes)
tools/build_db.dart        skrip impor JSON → assets/db/kitab.db
tools/wikisource_ke_json.dart  konversi wikitext Wikisource → data/kitab/<id>.json
docs/superpowers/          desain & rencana per tahap
.github/workflows/         build APK otomatis
```

## Perintah

```
flutter pub get
dart run tools/build_db.dart   # buat assets/db/kitab.db
flutter analyze
flutter test
flutter build apk --release
```

## Status terkini

- **Tahap 0 — selesai.** Build GitHub Actions hijau (APK ±20 MB). Pemilik memakai iPhone;
  target pengguna Android, jadi APK diuji di HP Android bila tersedia.
- **Tahap 1 — selesai.** Penyeragam teks Arab, format JSON +
  validasi, skema kitab.db + FTS5 trigram, `tools/build_db.dart`, konverter Wikisource,
  kitab contoh **Al-Ushul Ats-Tsalatsah** (4 bab, 85 segmen). 39 tes lulus.
- Ditunda: Al-Arba'un (Wikisource memuat syarah tanpa nama penulis) dan Kitab At-Tauhid
  (paragraf terduplikasi) — lihat `data/SUMBER.md`. Direncanakan masuk di Tahap 6.
- **Tahap 2 — selesai.** Beranda (6 kategori + ornamen bintang delapan), daftar kitab
  per kategori, daftar isi + sumber/lisensi. Ketuk bab → pesan "hadir di Tahap 3". 52 tes lulus.
- Berikutnya: **Tahap 3** — pembaca: font, RTL, ukuran huruf, mode malam, lanjutkan bacaan.
