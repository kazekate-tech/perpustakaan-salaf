# Tahap 3: Pembaca Kitab — Rencana Implementasi

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Membaca kitab per bab (RTL), pindah bab, ukuran huruf, pilihan font, mode malam, dan melanjutkan bacaan terakhir dari Beranda/Daftar Isi.

**Architecture:** `user.db` (folder aplikasi, bisa ditulis) dengan migrasi `PRAGMA user_version`; `RepositoriPengguna` untuk posisi baca & pengaturan; `PengaturanBaca` (ChangeNotifier) supaya mode malam/huruf langsung berlaku. Satu bab ditampilkan dalam `SingleChildScrollView` + `Column` (bab kecil) sehingga posisi segmen bisa diukur dan dipulihkan dengan `Scrollable.ensureVisible`.

**Tech Stack:** Flutter 3.50.3, `sqlite3`, font Amiri & Scheherazade New (SIL OFL).

**Spec:** `docs/superpowers/specs/2026-12-16-perpustakaan-salaf-design.md`

## Global Constraints

- Posisi baca merujuk (kitab_id, nomor segmen) — bukan segmen.id.
- Ukuran huruf 18–44 (awal 26), langkah 2. Font: `Amiri` (awal) atau `Scheherazade New`.
- Mode malam berlaku di seluruh aplikasi; warna `WarnaSalaf`.

## Review Focus

- Posisi tersimpan menunjuk segmen yang sudah tidak ada (kitab diperbarui): buka bab pertama, tidak crash.
- Ukuran huruf terbesar di layar kecil: teks membungkus, tidak meluber.
- Bab pertama/terakhir: tombol sebelumnya/berikutnya nonaktif.
- Kembali dari pembaca: kartu "Lanjutkan bacaan" di Beranda langsung muncul/terbarui.
- Mode malam: kartu & teks tetap terbaca (kontras cukup).

---

### Task 1: user.db & RepositoriPengguna
**Files:** `lib/data/repositori_pengguna.dart`; Test `test/data/repositori_pengguna_test.dart`
**Produces:** `RepositoriPengguna(Database, {int Function()? jam})`, `simpanPosisi(String, int)`, `posisi(String) → PosisiBaca?`, `posisiTerakhir() → PosisiBaca?`, `bacaPengaturan() → Pengaturan`, `simpanPengaturan(Pengaturan)`
- [x] Tes: migrasi membuat tabel & user_version=1; posisi simpan/perbarui/terakhir; pengaturan awal & tersimpan; ukuran dibatasi 18–44.

### Task 2: Query bab & segmen
**Files:** `lib/data/repositori_kitab.dart`; Test `test/data/repositori_kitab_test.dart`
**Produces:** `segmenBab(int babId) → List<Segmen>`, `babDenganNomor(String kitabId, int nomor) → Bab?`
- [x] Tes: segmen urut dengan nomor; bab yang memuat nomor; nomor tak ada → null.

### Task 3: Layar pembaca, pengaturan, lanjutkan
**Files:** `lib/fitur/pembaca/pembaca_page.dart`, `lib/fitur/pembaca/lembar_pengaturan.dart`, `lib/data/pengaturan_baca.dart`, Beranda, Daftar Isi, `lib/core/tema.dart`, `lib/main.dart`; Test `test/widget_test.dart`
- [x] Tes widget: buka bab → teks tampil; berikutnya/sebelumnya; tombol nonaktif di ujung; ubah ukuran huruf; mode malam; kembali ke Beranda → "Lanjutkan bacaan" → membuka bab yang benar.
