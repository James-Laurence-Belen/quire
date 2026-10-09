"""Sizes build/icon/*.png (from tool/make_icon_test.dart) into Android's
launcher icons: legacy squares, plus an adaptive icon on Quire's paper."""
import os
from PIL import Image

RES = 'android/app/src/main/res'
DENSITIES = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}

legacy = Image.open('build/icon/legacy.png').convert('RGBA')
fore = Image.open('build/icon/foreground.png').convert('RGBA')
for name, k in DENSITIES.items():
    d = f'{RES}/mipmap-{name}'
    os.makedirs(d, exist_ok=True)
    legacy.resize((round(48 * k),) * 2, Image.LANCZOS).save(f'{d}/ic_launcher.png')
    fore.resize((round(108 * k),) * 2, Image.LANCZOS).save(
        f'{d}/ic_launcher_foreground.png')

os.makedirs(f'{RES}/mipmap-anydpi-v26', exist_ok=True)
with open(f'{RES}/mipmap-anydpi-v26/ic_launcher.xml', 'w', newline='\n') as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
</adaptive-icon>
''')
with open(f'{RES}/values/ic_launcher_background.xml', 'w', newline='\n') as f:
    f.write('''<?xml version="1.0" encoding="utf-8"?>
<resources>
    <!-- Quire's paper. -->
    <color name="ic_launcher_background">#EADFCB</color>
</resources>
''')
print('icons written')
