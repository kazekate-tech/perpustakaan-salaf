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
| `sqlite3` + `sqlite3_flutter_libs` (bukan `sqflite`) | FTS5 tidak dijamin ada di SQLite bawaan HP |
| Dua database: `kitab.db` (aset, hanya dibaca) & `user.db` (data pengguna) | Memperbarui kitab tidak menghapus bookmark/catatan |
| Teks punya `teks_asli` + `teks_polos` (tanpa harakat, huruf diseragamkan) | Pencarian tidak terpengaruh harakat |
| Skrip impor JSON → SQLite ditulis dalam Dart | Fungsi penyeragam teks dipakai bersama aplikasi & skrip |
| Font Amiri & Scheherazade New (SIL OFL) | Bebas lisensi, jelas untuk teks Arab |
| Aplikasi non-komersial → teks berlisensi NC boleh dipakai dengan atribusi | Jawaban pemilik: "selalu gratis" |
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
lib/core/                  tema & warna (nanti: penyeragam teks Arab)
lib/fitur/<fitur>/         satu folder per layar/fitur
test/                      pengujian
data/kitab/*.json          (Tahap 1) sumber teks kitab
tools/build_db.dart        (Tahap 1) skrip impor JSON → assets/db/kitab.db
docs/superpowers/          desain & rencana per tahap
.github/workflows/         build APK otomatis
```

## Perintah

```
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

## Status terkini

- **Tahap 0 — Kerangka & build otomatis:** kode selesai (analyze & test lulus di cloud).
  Menunggu: build pertama di GitHub Actions hijau dan APK dicoba di HP pemilik.
- Berikutnya: **Tahap 1** — format JSON, penyeragam teks Arab + tes, skrip impor, 1 kitab contoh
  (cek lisensi OpenITI vs Wikisource Arab dulu).
