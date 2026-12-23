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
| Font Amiri (awal) & Scheherazade New (SIL OFL); semua teks Arab lewat widget `TeksArab` (RTL + font) | Bebas lisensi, jelas untuk teks Arab |
| user.db: migrasi lewat `PRAGMA user_version` (daftar `_migrasi` di repositori_pengguna.dart — jangan ubah langkah lama, tambah di akhir) | Data pengguna aman saat aplikasi diperbarui |
| `Layanan.dari(context)` (InheritedWidget) memberi kitab, pengguna, pengaturan ke semua layar | Tidak perlu meneruskan repositori lewat konstruktor |
| Pembaca: satu bab per layar (SingleChildScrollView + Column); posisi = paragraf teratas terlihat, disimpan saat gulir berhenti | Bab kecil; posisi bisa dipulihkan dengan ensureVisible |
| Callback pengaturan memakai `pengaturan.value` terbaru, bukan nilai dari builder | Ketukan cepat tidak saling menimpa (bug yang pernah ditemukan) |
| Pencarian: kata kunci dinormalkan, dipecah per kata; kata ≥ 3 huruf → frasa FTS5 (AND), kata < 3 huruf → `instr()`; batas 200 hasil | Trigram tidak bisa < 3 huruf; kata pendek tetap bisa menyaring |
| Penanda kata (sorot) dihitung di Dart: `petakanPolos` memetakan teks polos ke huruf di teks asli (`cariRentang`, `buatCuplikan` di arab_normal.dart) | Kata ditandai tepat di teks berharakat; diuji cocok dengan `teks_polos` semua kitab |
| Pencarian langsung saat mengetik (tanpa jeda) | FTS cepat; mudah diuji |
| Tanda (tabel `bookmark`) & catatan (tabel `catatan`) terpisah, satu per paragraf, di user.db versi 2 | Menghapus tanda tidak menghapus catatan; catatan kosong = hapus |
| Pembaca: tekan lama paragraf → lembar aksi (tandai, catatan, salin); paragraf bertanda bergaris emas di kanan | Satu gerakan untuk semua aksi paragraf |
| kitab.db disalin dari aset ke folder aplikasi hanya bila `assets/db/kitab.versi` (SHA1, dibuat build_db) berubah | Cepat saat dibuka; otomatis diperbarui saat APK baru dipasang |
| Tes widget memakai data uji lewat `test/bantuan_uji.dart` (`bukaAplikasi`, `layananUji`) | Tanpa paket state management |
| Pratinjau layar: `flutter test --update-goldens test_pratinjau` → PNG di `test_pratinjau/out/` | Pemilik memakai iPhone, tidak bisa memasang APK; gambar ini dikirim sebagai pratinjau |
| Aplikasi non-komersial → teks berlisensi NC boleh dipakai dengan atribusi | Jawaban pemilik: "selalu gratis" |
| Sumber teks: **Wikisource Arab** (CC BY-SA 4.0), dan **OpenITI** (CC BY-NC-SA 4.0) untuk kitab yang tidak ada atau kurang baik di Wikisource | OpenITI disetujui pemilik 2026-12-23. Lisensinya non-komersial, jadi aplikasi harus tetap gratis; sebagian teksnya berasal dari Asy-Syamilah (syaratnya tidak jelas). Rincian: `data/SUMBER.md` |
| Cara menambah kitab: simpan wikitext di `data/sumber/wikisource/`, buat `<id>.meta.json`, jalankan `tools/wikisource_ke_json.dart`, catat di SUMBER.md | Bisa diulang & diperiksa |
| Jaringan cloud: environment `perpustakaan-salaf` mengizinkan ar.wikisource.org & zenodo.org | Zenodo dulu menolak server cloud; sejak 2026-12-23 bisa dibuka |
| Kunci rilis: Gradle membaca env `KUNCI_RILIS_FILE` & `KUNCI_RILIS_SANDI` (alias `kitabsalaf`, PKCS12); workflow mengisinya dari Secrets `KUNCI_RILIS_BASE64` & `KUNCI_RILIS_SANDI`; tanpa Secrets → kunci debug | Kunci tidak pernah masuk git; build PC/PR tetap jalan. Panduan: `docs/PANDUAN-KUNCI-RILIS.md` |
| Konverter Wikisource: `buang_bagian` (regex judul) & `buang_baris` (nomor baris + awal teks yang harus cocok) | Perbaikan sumber tercatat & bisa diulang; gagal bila file sumber berubah |
| Konverter: `isi_template` (isi template Qur'an yang hanya berisi nomor ayat, diambil dari halaman versi "templates=expand" yang disimpan) | Ayat tetap dari sumber, bukan diketik dari ingatan |
| Konverter: `halaman` (gabung banyak sub-halaman Wikisource, revisi per halaman dicatat) & `level_bab` (sub-judul «فصل» jadi paragraf) | Kitab besar (Ighatsatul Lahfan: 48 halaman) tetap bisa diulang & diperiksa |
| Konverter OpenITI (`tools/openiti_ke_json.dart`): berkas dikunci dengan SHA-256; `judul_lanjutan` (judul bab yang bersambung ke paragraf berikutnya), `buang_baris` (paragraf penyunting: nomor baris + awal teks yang harus cocok), `ejaan` (kata utuh, dipakai lebih dulu), dan `koreksi` (cari/ganti/alasan, harus ketemu tepat satu kali; `\n` = batas paragraf) di meta. Sesudah konversi, cek tanda hubung yang tidak berpasangan: di teks digital satu tanda hubung sering dipakai bersama oleh sisipan dan doa singkat | Bisa diulang & diperiksa; tidak ada perubahan diam-diam |
| 'Umdatul Ahkam dibandingkan dengan enam cetakan lain. Yang diperbaiki: salah ketik teks digital, dan kata yang terpotong bila ada di cetakan lain. Bacaan yang didukung cetakan induknya (D1) dibiarkan. Kode cetakan (D1, DQ, Z, AT, FK, MQ) dijelaskan di `_konversi.pembanding` pada meta | Setiap perbaikan punya bukti; aturan lengkapnya di `data/SUMBER.md` |
| Koreksi teks kitab hanya untuk salah ketik yang jelas, dengan bukti mushaf atau cetakan pembanding; perbedaan riwayat/naskah dibiarkan | Tidak "membetulkan" kitab dari ingatan |
| Nomor bab yang tampil = nomor di judul bab bila judulnya bernomor (`nomorTampilBab`), bab tanpa nomor = "Mukadimah" | Lingkaran "71" untuk «70 - باب …» membingungkan |
| Judul Wikisource tanpa isi digabung ke judul berikutnya ("A • B") | Tidak ada kata yang hilang (dicek dengan hitung kata) |
| Tiap kitab baru dicek: hitungan kata JSON = hitungan kata sumber | Bukti tidak ada teks yang hilang/terpotong |
| Ikon dibuat lewat golden test (`test_pratinjau/ikon_test.dart`) lalu `python3 tools/buat_ikon.py` | Kaligrafi «كتب» dibentuk benar oleh Flutter + Amiri |
| Amiri jadi `fontFamilyFallback` tema | Teks Arab di tengah teks Indonesia (sumber, catatan) tampil rapi |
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
lib/fitur/<fitur>/         satu folder per layar: beranda, daftar_kitab, daftar_isi, pembaca, pencarian, tanda, tentang
lib/data/repositori_kitab.dart  query kitab.db; repositori_pengguna.dart  user.db (posisi, pengaturan, tanda, catatan)
lib/data/layanan.dart      Layanan + PengaturanBaca; penyiap_database.dart  salin aset → folder aplikasi
assets/fonts/              Amiri + teks lisensi OFL
test_pratinjau/            pembuat gambar pratinjau layar (tidak dijalankan CI)
test/                      pengujian
data/kategori.json         6 kategori
data/kitab/*.json          sumber teks kitab (satu file per kitab)
data/sumber/               teks mentah dari sumber + <id>.meta.json (bahan konversi)
data/SUMBER.md             sumber & lisensi tiap kitab/font (wajib; dicek tes)
tools/build_db.dart        skrip impor JSON → assets/db/kitab.db
tools/wikisource_ke_json.dart  konversi wikitext Wikisource → data/kitab/<id>.json
tools/openiti_ke_json.dart  konversi teks OpenITI → data/kitab/<id>.json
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
- **Tahap 3 — selesai.** Pembaca per bab (RTL, ornamen), pindah bab, ukuran huruf 18–44,
  font Amiri/Scheherazade New, mode malam (seluruh aplikasi), posisi baca otomatis,
  "Lanjutkan bacaan" di Beranda & Daftar Isi. 67 tes lulus.
- **Tahap 4 — selesai.** Pencarian teks Arab di semua kitab (kotak cari di Beranda),
  tidak terpengaruh harakat, potongan kata, kata ditandai emas di hasil & di pembaca,
  ketuk hasil → langsung ke paragrafnya. 99 tes lulus.
- Pemilik **menyetujui** usulan Tahap 6: Al-Arba'un hanya matan (syarah dibuang),
  Kitab At-Tauhid paragraf ganda dibuang.
- **Tahap 5 — selesai.** Tanda (bookmark) & catatan pribadi per paragraf (tekan lama),
  salin teks, halaman "Tanda & Catatan" dari Beranda (ketuk → buka paragraf, hapus dengan
  konfirmasi). user.db migrasi ke versi 2 (data lama aman, diuji). 111 tes lulus.
- **Tahap 6 — selesai.** 3 kitab: Al-Ushul Ats-Tsalatsah, Kitab At-Tauhid
  (66 bab), Al-Arba'in An-Nawawiyah (42 hadits, matan). Halaman Tentang, ikon bintang
  delapan + «كتب», latar pembuka hijau, kunci rilis aktif (Secrets sudah diisi 2026-12-17;
  sidik jari SHA-256 sertifikat: `ed58b743…6980eb`, dilaporkan tiap build sebagai catatan).
  119 tes lulus.
- **Tahap 7 — kitab tambahan (selesai di repo).** +7 kitab dari Wikisource: Al-Qawa'id Al-Arba',
  Nawaqidhul Islam, Kasyfu Asy-Syubuhat, Al-Aqidah Al-Wasithiyah, Lum'atul I'tiqad,
  Syarhus Sunnah (Al-Barbahari), Al-Kalim Ath-Thayyib. Total 10 kitab, 1969 segmen. 128 tes lulus.
  'Umdatul Ahkam dan Riyadhus Shalihin di Wikisource tidak layak dipakai; diambil dari OpenITI, lihat di bawah.
- **Kaze Dzikir** = aplikasi lain milik pemilik (kode di PC pemilik, `D:\Backup\Skil Android\dzikir_app`,
  bukan di GitHub). Menu "Kajian Al-Ihsan" berisi jadwal kajian + kitab yang dikaji. Kitab dari
  jadwal itu ditambahkan ke sini bila teksnya bebas hak cipta: **Ighatsatul Lahfan** (Ibnul Qayyim,
  48 bab, 4346 segmen) sudah masuk; Syarhus Sunnah matan sudah ada (syarah "Irsyadus Sari" modern → tidak).
  Total 11 kitab, 6315 segmen, 134 tes lulus.
- **Jadwal kajian lengkap sudah diterima dan dicek (2026-12-23).** Hasil per kitab: `data/SUMBER.md`,
  bagian "Catatan riset (2026-12-23)". Pemilik **menyetujui** OpenITI sebagai sumber:
  - **Riyadhus Shalihin** sudah masuk: mukadimah + 372 bab, 1896 hadits, 2884 segmen, 38 salah ketik
    diperbaiki (tercatat di meta). Total 12 kitab, 9199 segmen, 172 tes lulus.
  - **'Umdatul Ahkam** sudah masuk: 82 bab, 430 hadits, 572 segmen, matan saja (518 paragraf
    penjelasan penyunting dibuang), 61 salah ketik/bagian hilang diperbaiki (tercatat di meta).
    Total 13 kitab, 9771 segmen, 185 tes lulus.
  - Semua kitab klasik di jadwal kajian yang boleh dipakai sekarang sudah masuk. Sisanya kitab modern
    (perlu izin tertulis) atau Tafsir As-Sa'di (menunggu 1 Januari 2028).
- Ide berikutnya (belum disetujui): ekspor/cadangan tanda & catatan,
  rilis Play Store / F-Droid, serial video edukasi.
