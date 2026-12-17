# Panduan kunci rilis (tanda tangan APK)

Setiap APK Android "ditandatangani" dengan sebuah kunci. HP hanya mau memasang
**pembaruan** bila kuncinya sama dengan versi yang sudah terpasang. Jadi kunci ini
seperti stempel resmi aplikasi: **simpan baik-baik dan jangan sampai hilang atau bocor.**

## Isi kunci

| Nama | Isi |
|---|---|
| File kunci | `kunci-rilis-kitab-salaf.p12` (format PKCS12, alias `kitabsalaf`, berlaku ±27 tahun) |
| `KUNCI_RILIS_BASE64` | isi file kunci yang diubah menjadi teks (untuk GitHub Secrets) |
| `KUNCI_RILIS_SANDI` | sandi kunci (24 huruf/angka) |

File-file ini **tidak pernah** dimasukkan ke git (`.gitignore` menolak `*.p12`, `*.jks`).

## Memasukkan kunci ke GitHub (sekali saja)

1. Buka repo `perpustakaan-salaf` di GitHub (lewat browser, mis. Safari; aplikasi
   GitHub belum bisa mengatur Secrets).
2. **Settings** → **Secrets and variables** → **Actions** → **New repository secret**.
3. Name: `KUNCI_RILIS_BASE64`, Secret: tempel seluruh isi file `KUNCI_RILIS_BASE64.txt`.
   Tekan **Add secret**.
4. Ulangi: Name `KUNCI_RILIS_SANDI`, Secret: isi `KUNCI_RILIS_SANDI.txt`.
5. Tab **Actions** → **Build APK** → **Run workflow**. Di log langkah
   "Siapkan kunci rilis" tertulis "Memakai kunci rilis." Kalau belum diisi, tertulis
   peringatan dan APK memakai kunci debug (tetap bisa dipasang untuk uji coba).

## Setelah kunci rilis dipakai

- APK lama (kunci debug) harus di-**uninstall sekali** sebelum memasang APK baru.
  Tanda & catatan di HP uji ikut terhapus saat uninstall.
- Simpan cadangan file kunci + sandi di dua tempat aman (mis. Google Drive pribadi dan
  flashdisk). Untuk Play Store, aktifkan "Play App Signing": kunci ini menjadi
  *upload key* yang masih bisa diganti lewat Google bila hilang.

## Membuat kunci baru (bila suatu saat perlu, di PC)

```
keytool -genkeypair -storetype PKCS12 -keystore kunci-rilis-kitab-salaf.p12 \
  -alias kitabsalaf -keyalg RSA -keysize 4096 -validity 10000
base64 -w0 kunci-rilis-kitab-salaf.p12 > KUNCI_RILIS_BASE64.txt   # Windows: certutil -encode
```
