# Tahap 0: Kerangka Proyek — Rencana Implementasi

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** APK kosong yang ter-build otomatis di GitHub Actions dan bisa dipasang di HP.

**Architecture:** Proyek Flutter khusus Android di akar repo; satu layar Beranda sementara; workflow CI menjalankan analyze, test, lalu build APK dan mengunggahnya sebagai artifact.

**Tech Stack:** Flutter 3.50.3 (Dart 3.14.3), `material_ui`, GitHub Actions (Java 21, subosito/flutter-action).

**Spec:** `docs/superpowers/specs/2026-12-16-perpustakaan-salaf-design.md`

## Global Constraints

- applicationId: `org.perpustakaansalaf.perpustakaan_salaf`; label di HP: `Kitab Salaf`.
- Warna: hijau tua `#1F4D3A`, krem `#F7F1E3`, emas `#B8955A`; tanpa gambar makhluk bernyawa.
- Semua teks antarmuka dalam Bahasa Indonesia; teks Arab dibungkus `Directionality(rtl)`.

## Review Focus

- APK dipasang di HP Android lama (minSdk bawaan Flutter): aplikasi harus tetap terbuka.
- Teks Arab di Beranda tampil kanan-ke-kiri, tidak terbalik/terpotong.
- Build CI gagal kalau `flutter analyze` atau `flutter test` gagal (tidak menghasilkan APK rusak).

---

### Task 1: Kerangka Flutter + Beranda sementara

**Files:** Create `lib/main.dart`, `lib/core/tema.dart`, `lib/fitur/beranda/beranda_page.dart`; Test `test/widget_test.dart`

**Interfaces:** Produces `AplikasiSalaf` (widget akar), `temaTerang()`, `temaGelap()`, `WarnaSalaf`.

- [x] Tes: `Beranda menampilkan nama aplikasi Indonesia dan Arab` — `find.text('Perpustakaan Kitab Salaf')` dan `find.text('مكتبة كتب السلف')` masing-masing `findsOneWidget`.
- [x] Implementasi; `flutter analyze` → "No issues found!"; `flutter test` → "All tests passed!"

### Task 2: Build APK otomatis

**Files:** Create `.github/workflows/build-apk.yml`

- [x] Workflow: push ke `main`, pull request, dan manual (`workflow_dispatch`); langkah pub get → analyze → test → `flutter build apk --release` → upload artifact `perpustakaan-salaf-apk`.
- [x] Verifikasi: run di tab Actions berwarna hijau (dicoba di HP: menunggu pemilik) dan artifact bisa diunduh lalu dipasang di HP.

### Task 3: Dokumentasi

**Files:** Create `CLAUDE.md`, `README.md`, spec dan rencana ini.

- [x] CLAUDE.md berisi ringkasan, keputusan penting, status terkini.
