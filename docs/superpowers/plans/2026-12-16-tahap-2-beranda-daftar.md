# Tahap 2: Beranda, Daftar Kitab, Daftar Isi — Rencana Implementasi

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Pengguna bisa menjelajah Beranda (6 kategori) → daftar kitab per kategori → daftar bab sebuah kitab, dengan data dari `kitab.db` yang ikut di dalam APK.

**Architecture:** `kitab.db` disalin dari aset ke folder dokumen aplikasi saat versi aset berubah (penanda SHA1 di `assets/db/kitab.versi`). `RepositoriKitab` membungkus query SQLite (sinkron, cepat untuk data kecil). Layar menerima repositori lewat konstruktor, sehingga tes widget memakai database dari data uji.

**Tech Stack:** Flutter 3.50.3, `sqlite3` 3.x, `path_provider`, `crypto`.

**Spec:** `docs/superpowers/specs/2026-12-16-perpustakaan-salaf-design.md`

## Global Constraints

- Teks Arab selalu `TextDirection.rtl`; antarmuka Bahasa Indonesia.
- Warna `WarnaSalaf`; ornamen geometris saja (tanpa makhluk bernyawa).
- Tahun wafat ditampilkan "w. <H> H / <M> M"; bagian yang kosong tidak ditampilkan.

## Review Focus

- Kategori tanpa kitab: tampil pesan ramah, bukan layar kosong.
- Kitab tanpa tahun wafat: kartu tetap rapi.
- Aplikasi diperbarui dengan kitab.db baru: database lama diganti (penanda versi beda).
- Gagal membuka database: tampil pesan kesalahan, bukan layar putih.

---

### Task 1: Penyiapan database dari aset
**Files:** `lib/data/penyiap_database.dart`, `tools` (build_db menulis `kitab.versi`); Test `test/data/penyiap_database_test.dart`
**Produces:** `Future<File> siapkanDatabaseKitab({required Directory folder, required Future<String> Function() bacaVersiAset, required Future<List<int>> Function() bacaBytesAset})`
- [x] Tes: salin pertama kali; tidak menyalin ulang bila versi sama; menyalin ulang bila versi beda.

### Task 2: RepositoriKitab
**Files:** `lib/data/model.dart`, `lib/data/repositori_kitab.dart`; Test `test/data/repositori_kitab_test.dart`
**Produces:** `daftarKategori() → List<Kategori>`, `kitabDalamKategori(String slug) → List<KitabRingkas>`, `daftarBab(String kitabId) → List<Bab>`
- [x] Tes: 6 kategori urut + jumlah kitab; kitab per kategori; bab + jumlah segmen; kitab tak dikenal → kosong.

### Task 3: Layar
**Files:** `lib/fitur/beranda/beranda_page.dart`, `lib/fitur/daftar_kitab/daftar_kitab_page.dart`, `lib/fitur/daftar_isi/daftar_isi_page.dart`, `lib/core/ornamen.dart`, `lib/core/teks_arab.dart`, `lib/main.dart`; Test `test/widget_test.dart`
- [x] Tes widget: Beranda → ketuk "Hadits" → "Kitab Uji" + "w. 676 H / 1277 M" → ketuk → "الباب الأول"; kategori kosong → pesan; database gagal → pesan kesalahan.
