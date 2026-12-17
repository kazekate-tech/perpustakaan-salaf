# Tahap 5 — Tanda (bookmark) & catatan pribadi

## Keputusan
- user.db migrasi versi 2 (langkah baru di akhir `_migrasi`):
  `bookmark(kitab_id, nomor, dibuat)` dan `catatan(kitab_id, nomor, isi, dibuat, diperbarui)`,
  keduanya PRIMARY KEY (kitab_id, nomor) → satu tanda & satu catatan per paragraf.
  Tanda dan catatan terpisah: menghapus tanda tidak menghapus catatan.
- Simpan catatan kosong = hapus catatan.
- Pembaca: tekan lama paragraf → lembar aksi: Tandai/Hapus tanda, Tulis/Ubah catatan, Salin teks.
  Paragraf bertanda diberi garis emas di sisi kanan; catatan tampil di bawah paragraf (ketuk = ubah).
- Beranda: kartu "Tanda & Catatan" (jumlah tersimpan) → halaman daftar, urut terbaru;
  ketuk → buka paragrafnya; tombol hapus (dengan konfirmasi) menghapus tanda + catatan paragraf itu.
- Paragraf yang sudah tidak ada (kitab diperbarui) tetap tampil di daftar dengan keterangan, bisa dihapus.

## Langkah
- [x] Migrasi v2 + API repositori + uji (termasuk migrasi dari v1 tidak menghapus data)
- [x] `RepositoriKitab.segmen(kitabId, nomor)` + uji
- [x] Pembaca: tekan lama, lembar aksi, dialog catatan, penanda paragraf
- [x] Halaman Tanda & Catatan + kartu di Beranda
- [x] Uji widget, pratinjau, CLAUDE.md, README, CI hijau
