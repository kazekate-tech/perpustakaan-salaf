"""Memasang ikon aplikasi ke android/app/src/main/res.

Bahan: test_pratinjau/out/ikon-penuh.png & ikon-depan.png (1024 px), dibuat oleh
    flutter test --update-goldens test_pratinjau/ikon_test.dart
Jalankan dari folder proyek:  python3 tools/buat_ikon.py   (butuh Pillow)
"""
from pathlib import Path

from PIL import Image

RES = Path('android/app/src/main/res')
KEPADATAN = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}

penuh = Image.open('test_pratinjau/out/ikon-penuh.png').convert('RGBA')
depan = Image.open('test_pratinjau/out/ikon-depan.png').convert('RGBA')

for nama, k in KEPADATAN.items():
    folder = RES / f'mipmap-{nama}'
    folder.mkdir(parents=True, exist_ok=True)
    # Ikon biasa 48 dp; lapisan depan ikon adaptif 108 dp.
    penuh.resize((round(48 * k),) * 2, Image.LANCZOS).save(folder / 'ic_launcher.png')
    depan.resize((round(108 * k),) * 2, Image.LANCZOS).save(
        folder / 'ic_launcher_foreground.png')

(RES / 'mipmap-anydpi-v26').mkdir(exist_ok=True)
(RES / 'mipmap-anydpi-v26' / 'ic_launcher.xml').write_text(
    '<?xml version="1.0" encoding="utf-8"?>\n'
    '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
    '    <background android:drawable="@color/ic_launcher_background"/>\n'
    '    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>\n'
    '</adaptive-icon>\n')
(RES / 'values' / 'warna_ikon.xml').write_text(
    '<?xml version="1.0" encoding="utf-8"?>\n'
    '<resources>\n'
    '    <!-- hijau tua #1F4D3A (WarnaSalaf.hijauTua) -->\n'
    '    <color name="ic_launcher_background">#1F4D3A</color>\n'
    '</resources>\n')
print('Ikon terpasang di', RES)
