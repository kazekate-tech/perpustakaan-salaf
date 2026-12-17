# Sumber & Lisensi

Setiap kitab dan font yang masuk ke aplikasi WAJIB dicatat di sini
(pengujian otomatis akan gagal kalau sebuah kitab belum tercatat).
Aplikasi ini **gratis dan non-komersial**.

## Kitab

| Kitab | id | Sumber teks | Lisensi | Status |
|---|---|---|---|---|
| Al-Ushul Ats-Tsalatsah — Syaikh Muhammad bin Abdul Wahhab (w. 1206 H) | `ushul-tsalatsah` | Wikisource Arab «الأصول الثلاثة», [revisi 530551](https://ar.wikisource.org/w/index.php?oldid=530551) (3 Juni 2025). File asli: `sumber/wikisource/ushul-tsalatsah.wiki` (SHA1 `d3f3bdbd556fc88ed7d36b2fdcd42def2ca0d5da`) | CC BY-SA 4.0 | ✅ Dipakai |
| Al-Arba'in An-Nawawiyah — Imam An-Nawawi (w. 676 H) | `arbain-nawawiyah` | Wikisource Arab «الأربعون النووية», [revisi 500107](https://ar.wikisource.org/w/index.php?oldid=500107) (6 Agustus 2024). File asli: `sumber/wikisource/arbain-nawawiyah.wiki` (SHA1 `a43e3732a9bc18fc3bed042c8ac2fe3535639e95`) | CC BY-SA 4.0 | ✅ Dipakai — **matan 42 hadits saja** (keputusan pemilik 2026-12-17): bagian «شرح وفوائد الحديث» (penulis tidak disebut) dibuang. Muqaddimah An-Nawawi tidak ada di sumber. |
| Kitab At-Tauhid — Syaikh Muhammad bin Abdul Wahhab (w. 1206 H) | `kitab-tauhid` | Wikisource Arab «كتاب التوحيد الذي هو حق الله على العبيد», [revisi 391565](https://ar.wikisource.org/w/index.php?oldid=391565) (1 Februari 2022). File asli: `sumber/wikisource/kitab-tauhid.wiki` (SHA1 `5a9888b8ef010137bdc3268dda0bd7336ea3612a`) | CC BY-SA 4.0 | ✅ Dipakai — baris 15 & 17 (paragraf Ibnu Mas'ud & Mu'adz yang tercetak dobel di tempat yang salah) dibuang (keputusan pemilik 2026-12-17); salinan di tempat yang benar (baris 29 & 31) tetap. |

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

Setiap hasil konversi diperiksa dengan menghitung kata sumber vs hasil:

- `arbain-nawawiyah`: 2.601 kata matan di sumber = 2.601 kata hasil, tidak ada yang hilang/bertambah.
- `kitab-tauhid`: 14.656 kata, tidak ada yang hilang selain dua paragraf dobel yang sengaja dibuang
  (lihat `buang_baris` di `sumber/kitab-tauhid.meta.json`); judul bab «كتاب التوحيد» untuk bagian pembuka.
- Teks diambil **apa adanya** dari Wikisource dan belum dibandingkan kata per kata dengan
  cetakan kitab. Bila ada salah ketik, perbaiki di Wikisource lalu ambil revisi barunya
  (jangan mengetik ulang dari ingatan).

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
