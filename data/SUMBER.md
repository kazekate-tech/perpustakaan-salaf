# Sumber & Lisensi

Setiap kitab dan font yang masuk ke aplikasi WAJIB dicatat di sini
(pengujian otomatis akan gagal kalau sebuah kitab belum tercatat).
Aplikasi ini **gratis dan non-komersial**.

## Kitab

| Kitab | id | Sumber teks | Lisensi | Status |
|---|---|---|---|---|
| Al-Ushul Ats-Tsalatsah — Syaikh Muhammad bin Abdul Wahhab (w. 1206 H) | `ushul-tsalatsah` | Wikisource Arab «الأصول الثلاثة», [revisi 530551](https://ar.wikisource.org/w/index.php?oldid=530551) (3 Juni 2025). File asli: `sumber/wikisource/ushul-tsalatsah.wiki` (SHA1 `d3f3bdbd556fc88ed7d36b2fdcd42def2ca0d5da`) | CC BY-SA 4.0 | ✅ Dipakai |
| Al-Arba'un An-Nawawiyah — Imam An-Nawawi (w. 676 H) | – | Kandidat: Wikisource «الأربعون النووية» revisi 500107 | CC BY-SA 4.0 | ⚠️ Halaman itu juga memuat «شرح وفوائد الحديث» dari penulis yang tidak disebut; muqaddimah An-Nawawi tidak ada. Perlu keputusan. |
| Kitab At-Tauhid — Syaikh Muhammad bin Abdul Wahhab (w. 1206 H) | – | Kandidat: Wikisource «كتاب التوحيد الذي هو حق الله على العبيد» revisi 391565 | CC BY-SA 4.0 | ⚠️ Paragraf pembuka terduplikasi (kesalahan suntingan di Wikisource); perlu dibersihkan & dicek. |

### Ketentuan CC BY-SA 4.0 (untuk teks dari Wikisource)

- **Atribusi:** sebut Wikisource Arab dan tautan revisinya (kolom `sumber` di JSON;
  ditampilkan di halaman "Tentang" aplikasi pada Tahap 6).
- **Tandai perubahan:** kolom `lisensi` di JSON menyebut apa yang diubah
  (catatan kaki & format wiki dibuang, judul bab tambahan).
- **Berbagi serupa:** file JSON turunan (`data/kitab/<id>.json`) juga berlisensi CC BY-SA 4.0.
- Isi asli kitab (matan) karya ulama yang wafat berabad-abad lalu: domain publik.

### Cara konversi

```
dart run tools/wikisource_ke_json.dart data/sumber/<id>.meta.json
```

Hasil konversi `ushul-tsalatsah` diperiksa: dari 2.003 kata di Wikisource
(tanpa catatan kaki), tidak ada yang hilang; satu-satunya tambahan adalah judul bab «مقدمة».

### Catatan riset (2026-12-16)

**OpenITI** (github.com/OpenITI) — ketiga kitab tersedia (Shamela 0012836; Shamela
0000239/0011126; Shamela 0011318), tetapi **lisensi tidak tercantum** di repo maupun
metadata teks. Halaman Zenodo (tempat lisensi resmi) menolak akses dari server cloud.
Teks asalnya dari Al-Maktabah Asy-Syamilah, yang syarat pemakaiannya tidak jelas.
→ Tidak dipakai selama ada sumber yang lisensinya jelas.

## Font

| Font | File | Sumber | Lisensi |
|---|---|---|---|
| Amiri (Regular, Bold) | `assets/fonts/Amiri-*.ttf` | github.com/google/fonts `ofl/amiri` (Copyright 2010-2022 The Amiri Project Authors) | SIL Open Font License 1.1 — teks lengkap: `assets/fonts/Amiri-OFL.txt` |
| Scheherazade New (Regular, Bold) | `assets/fonts/ScheherazadeNew-*.ttf` | github.com/google/fonts `ofl/scheherazadenew` (Copyright 1994-2026 SIL Global; Reserved Font Names "Scheherazade" dan "SIL") | SIL Open Font License 1.1 — teks lengkap: `assets/fonts/ScheherazadeNew-OFL.txt`. Dipakai tanpa diubah. |
