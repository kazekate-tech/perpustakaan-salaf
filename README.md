# Perpustakaan Kitab Salaf

Aplikasi Android perpustakaan digital kitab-kitab ulama salaf yang bisa dibaca
**offline**. Gratis dan non-komersial.

> Status: **Tahap 0** — kerangka aplikasi dan build otomatis. Lihat `CLAUDE.md`.

## Cara mengunduh APK (dari HP)

1. Buka repo ini di GitHub, lalu buka tab **Actions**.
2. Ketuk hasil build teratas yang bertanda centang hijau ✅ (nama: **Build APK**).
3. Gulir ke bagian **Artifacts**, lalu ketuk **perpustakaan-salaf-apk**. File ZIP akan terunduh.
4. Buka file ZIP itu, lalu ketuk `app-release.apk` untuk memasangnya.
   Kalau HP bertanya soal "sumber tidak dikenal", izinkan untuk aplikasi pengelola file/browser Anda.

> Catatan: mengunduh artifact harus dalam keadaan login GitHub.

## Cara build sendiri (nanti di PC)

1. Pasang [Flutter](https://docs.flutter.dev/get-started/install/windows) 3.50.3 dan Android Studio.
2. `flutter pub get`
3. `flutter test`
4. `flutter build apk --release` → hasilnya di `build/app/outputs/flutter-apk/`.

## Lisensi

- Kode aplikasi: akan ditentukan (lihat `CLAUDE.md`).
- Teks kitab dan font: lisensinya dicatat per item di `data/SUMBER.md` (mulai Tahap 1).
