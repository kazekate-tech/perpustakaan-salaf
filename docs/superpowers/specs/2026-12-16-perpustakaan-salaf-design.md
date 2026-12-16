# Desain: Perpustakaan Kitab Salaf (MVP)

Disetujui pemilik proyek pada 2026-12-16.

## Tujuan dan alasan

Aplikasi Android perpustakaan digital kitab-kitab ulama salaf yang bisa dibaca
**100% offline**. Aplikasi ini **selalu gratis dan non-komersial**, diniatkan
sebagai amal. Pemilik proyek bukan programmer ahli, jadi semua penjelasan memakai
Bahasa Indonesia yang sederhana.

## Sasaran (MVP)

1. Beranda: daftar kategori (Aqidah, Hadits, Fiqih, Adab/Akhlak, Tafsir, Sirah) dan kartu "Lanjutkan bacaan".
2. Daftar kitab per kategori: judul, penulis, tahun wafat (H/M).
3. Pembaca: navigasi per bab/segmen, ukuran huruf bisa diubah, mode malam.
4. Pencarian teks Arab di seluruh kitab yang tidak terpengaruh harakat.
5. Bookmark dan catatan pribadi.
6. Melanjutkan bacaan terakhir.
7. Semua fitur berjalan offline.

## Bukan sasaran (untuk MVP)

- Sinkronisasi akun/cloud, unduh kitab dari internet, terjemahan, audio.
- Versi iOS atau web.

## Anti-sasaran (gagal meski "berfungsi")

- Memuat teks yang lisensinya tidak jelas atau melanggar hak cipta.
- Teks kitab yang salah ketik karena diketik dari ingatan.
- Gambar wajah atau makhluk bernyawa di tampilan.
- Catatan/bookmark pengguna hilang saat kitab diperbarui.

## Batasan

- Flutter (Dart), Android. Build APK lewat GitHub Actions (pemilik bekerja dari HP).
- SQLite + FTS5 lewat paket `sqlite3` + `sqlite3_flutter_libs` (SQLite dibawa sendiri,
  karena SQLite bawaan sebagian HP tidak punya FTS5).
- Font Arab berlisensi SIL OFL: Amiri dan Scheherazade New. Tata letak RTL yang benar.
- Nanti dilanjutkan di PC Windows (AMD Athlon 3000G, RAM 8GB): emulator berat,
  utamakan uji di HP lewat USB.

## Aturan konten

- Hanya teks klasik yang bebas hak cipta atau sumbernya jelas mengizinkan pemakaian ulang.
  Karena aplikasi non-komersial, lisensi NC (mis. CC BY-NC-SA) boleh dipakai dengan atribusi.
- Isi asli kitab (penulis wafat berabad-abad lalu) bebas hak cipta, tetapi ketikan/tahqiq
  digital bisa punya lisensi sendiri: periksa per sumber, catat di `data/SUMBER.md`.
- Catatan riset: README OpenITI di GitHub tidak mencantumkan lisensi (lisensinya ada di
  Zenodo, yang belum bisa diakses dari server cloud); banyak teksnya berasal dari
  Al-Maktabah Asy-Syamilah yang syarat pakainya tidak jelas. Wikisource Arab: CC BY-SA.
  Rencana: bandingkan kedua sumber per kitab, pilih yang lisensinya paling jelas.
  Kalau ragu: tandai dan tanyakan ke pemilik.
- Kitab contoh awal: Al-Arba'un An-Nawawiyah, Al-Ushul Ats-Tsalatsah, Kitab At-Tauhid.

## Pendekatan yang dipertimbangkan

| Pendekatan | Untung-rugi | Keputusan |
|---|---|---|
| `sqflite` (SQLite bawaan HP) | Mudah, tapi FTS5 tidak dijamin ada di semua HP | Ditolak |
| `sqlite3` + `sqlite3_flutter_libs` | SQLite + FTS5 selalu tersedia; APK sedikit lebih besar | **Dipilih** |
| Mesin pencari sendiri (indeks di memori) | Tanpa SQLite, tapi lambat & boros RAM untuk kitab besar | Ditolak |

Skrip impor ditulis dalam Dart (bukan Python) supaya fungsi penyeragam teks Arab
dipakai bersama oleh skrip impor dan aplikasi, sehingga hasil pencarian konsisten.

## Data

**Format sumber:** satu file JSON per kitab di `data/kitab/`:

```json
{
  "id": "arbain-nawawi", "kategori": "hadits",
  "judul_ar": "...", "judul_id": "...", "penulis_ar": "...", "penulis_id": "...",
  "wafat_h": 676, "wafat_m": 1277, "sumber": "...", "lisensi": "...",
  "bab": [ { "judul": "...", "segmen": ["..."] } ]
}
```

**kitab.db** (ikut di dalam APK, hanya dibaca), dibuat oleh `tools/build_db.dart`:
- `kategori(id, slug, nama_id, nama_ar, urutan)`
- `kitab(id, kategori_id, judul_ar, judul_id, penulis_ar, penulis_id, wafat_h, wafat_m, sumber, lisensi)`
- `bab(id, kitab_id, urutan, judul)`
- `segmen(id, kitab_id, bab_id, urutan, teks_asli, teks_polos)`
- `segmen_fts`: FTS5 atas `teks_polos` (external content = `segmen`)

**user.db** (di HP, bisa ditulis):
- `bookmark(id, kitab_id, segmen_id, dibuat)`
- `catatan(id, kitab_id, segmen_id, isi, dibuat, diubah)`
- `posisi_baca(kitab_id, segmen_id, diperbarui)`
- pengaturan: ukuran huruf, mode malam, font

**Penyeragaman teks Arab (teks_polos & kata kunci pencarian):** hapus harakat
(U+064B–U+065F, U+0670), tatwil (U+0640); أ إ آ ٱ → ا; ى → ي; ة → ه; ؤ → و; ئ → ي.

## Layar

1. Beranda 2. Daftar kitab 3. Daftar isi kitab 4. Pembaca 5. Pencarian
6. Bookmark & Catatan 7. Pengaturan & Tentang (termasuk sumber & lisensi tiap kitab)

Warna: hijau tua `#1F4D3A`, krem `#F7F1E3`, emas `#B8955A`. Ornamen geometris saja.

## Tahapan

| Tahap | Isi |
|---|---|
| 0 | Repo, kerangka Flutter, CLAUDE.md, build APK otomatis |
| 1 | Format JSON, penyeragam teks Arab + tes, skrip impor, 1 kitab contoh |
| 2 | Beranda, daftar kitab, daftar isi |
| 3 | Pembaca: font, RTL, ukuran huruf, mode malam, lanjutkan bacaan |
| 4 | Pencarian |
| 5 | Bookmark & catatan |
| 6 | 2 kitab lagi, ikon, halaman lisensi, APK rilis bertanda tangan sendiri |

Setiap tahap selesai dengan APK yang bisa diunduh dan dicoba sebelum lanjut.

## Diserahkan ke pembangun

Struktur widget, manajemen state, dan detail tampilan selama sesuai batasan di atas.
