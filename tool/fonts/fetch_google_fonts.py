"""Bundle the Google Fonts the game uses, so text looks the same offline.

google_fonts downloads fonts the first time they are drawn. Offline that
fails and Flutter falls back to a different font with different sizes,
which pushes the HUD and dialogs out of place. A font saved in the app's
assets as <Family>-<Variant>.ttf is used instead of downloading it.

This reads the exact files (hash and size) from the installed google_fonts
package, downloads them from fonts.gstatic.com, checks the hash, and saves
them to assets/google_fonts/.

    python tool/fonts/fetch_google_fonts.py <path to google_fonts package>
"""
import hashlib
import pathlib
import re
import sys
import urllib.request

# Dart method name -> weights to bundle (normal style; no italics are used).
FONTS = {
    'pressStart2p': None,  # None: every weight the font has
    'inter': [400, 500, 600, 700, 800, 900],
    'jetBrainsMono': [400, 500, 600, 700, 800],
}
WEIGHT_NAMES = {
    100: 'Thin', 200: 'ExtraLight', 300: 'Light', 400: 'Regular',
    500: 'Medium', 600: 'SemiBold', 700: 'Bold', 800: 'ExtraBold',
    900: 'Black',
}


def descriptors(package: pathlib.Path, method: str):
    part = package / 'lib/src/google_fonts_parts' / f'part_{method[0].lower()}.dart'
    src = part.read_text(encoding='utf-8')
    start = src.index(f'static TextStyle {method}(')
    body = src[start:src.index('static TextStyle', start + 20)]
    family = re.search(r"fontFamily: '([^']+)'", body).group(1)
    found = re.findall(
        r'fontWeight: FontWeight\.w(\d+),\s*fontStyle: FontStyle\.(\w+),\s*'
        r"\): const GoogleFontsFile\(\s*'([0-9a-f]{64})',\s*(\d+),",
        body,
    )
    return family, [(int(w), s, h, int(n)) for w, s, h, n in found]


def main():
    package = pathlib.Path(sys.argv[1])
    out = pathlib.Path(__file__).resolve().parents[2] / 'assets/google_fonts'
    out.mkdir(parents=True, exist_ok=True)
    for method, weights in FONTS.items():
        family, files = descriptors(package, method)
        for weight, style, digest, size in files:
            if style != 'normal' or (weights and weight not in weights):
                continue
            target = out / f'{family}-{WEIGHT_NAMES[weight]}.ttf'
            if target.exists() and hashlib.sha256(target.read_bytes()).hexdigest() == digest:
                print('ok  ', target.name)
                continue
            url = f'https://fonts.gstatic.com/s/a/{digest}.ttf'
            data = urllib.request.urlopen(url, timeout=60).read()
            if len(data) != size or hashlib.sha256(data).hexdigest() != digest:
                sys.exit(f'{target.name}: download does not match google_fonts')
            target.write_bytes(data)
            print('got ', target.name, len(data))


if __name__ == '__main__':
    main()
