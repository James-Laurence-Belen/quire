"""Sizes the rendered Quire artwork into Android and opaque iOS app icons."""
import argparse
import json
import os
from pathlib import Path

from PIL import Image

RES = 'android/app/src/main/res'
DENSITIES = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--platform', choices=['android', 'ios', 'all'], default='all')
args = parser.parse_args()

if args.platform in ('android', 'all'):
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

if args.platform in ('ios', 'all'):
    catalog = Path('ios/Runner/Assets.xcassets/AppIcon.appiconset')
    entries = json.loads((catalog / 'Contents.json').read_text())['images']
    with Image.open('build/icon/ios.png') as rendered:
        # iOS icons must have no alpha channel, including the marketing icon.
        if rendered.convert('RGBA').getchannel('A').getextrema() != (255, 255):
            raise ValueError('Render iOS artwork on a fully opaque background.')
        icon = rendered.convert('RGB')
    for entry in entries:
        points = float(entry['size'].split('x')[0])
        scale = float(entry['scale'].removesuffix('x'))
        pixels = round(points * scale)
        icon.resize((pixels, pixels), Image.Resampling.LANCZOS).save(
            catalog / entry['filename'])

print(f'{args.platform} icons written')
