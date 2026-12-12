"""Rearranges tileset images taller than 4096 px into more columns.

Many phone GPUs cannot hold a texture larger than 4096 x 4096. The pipoya
"base chip" sheets are 8 tiles wide and up to 4522 px tall, so on those
phones the map atlas fails to load (black or missing map). This script lays
the same tiles out in twice as many columns (16), keeping every tile's id:
tile N moves to column N % 16, row N // 16, and the .tsx gets the new
`columns`, `width` and `height`. Maps keep working unchanged, in the game and
in Tiled. Margin and spacing (extruded sheets) are kept.

Run from the project folder:  python tool/maps/reshape_tall_tilesets.py
It only changes sheets that are still taller than the limit, so running it
again does nothing.
"""

from __future__ import annotations

import glob
import os
import re
import xml.etree.ElementTree as ET

from PIL import Image

LIMIT = 4096
ROOT = os.path.join(os.path.dirname(__file__), '..', '..')


def reshape(tsx_path: str) -> bool:
    root = ET.parse(tsx_path).getroot()
    image = root.find('image')
    if image is None:
        return False
    height = int(image.get('height'))
    if height <= LIMIT:
        return False
    tw, th = int(root.get('tilewidth')), int(root.get('tileheight'))
    margin, spacing = int(root.get('margin', 0)), int(root.get('spacing', 0))
    count, cols = int(root.get('tilecount')), int(root.get('columns'))
    src = os.path.normpath(os.path.join(os.path.dirname(tsx_path), image.get('source')))
    if not os.path.exists(src):
        return False  # the picture is not in the project (unused tileset)
    sheet = Image.open(src).convert('RGBA')
    if sheet.height != height:
        print(f'skipped {tsx_path}: the picture is {sheet.width}x{sheet.height}, '
              f'the .tsx says {image.get("width")}x{height}')
        return False

    new_cols = cols
    while True:
        new_cols *= 2
        rows = -(-count // new_cols)
        new_h = 2 * margin + rows * th + (rows - 1) * spacing
        if new_h <= LIMIT:
            break
    new_w = 2 * margin + new_cols * tw + (new_cols - 1) * spacing
    out = Image.new('RGBA', (new_w, new_h), (0, 0, 0, 0))
    # Each tile is copied with the border around it (the extruded pixels in
    # the margin/spacing), so the padding keeps working.
    pad_l = margin if spacing == 0 else min(margin, spacing // 2) if margin else 0
    pad_r = spacing - pad_l if spacing else 0
    for tile in range(count):
        ox = margin + (tile % cols) * (tw + spacing)
        oy = margin + (tile // cols) * (th + spacing)
        nx = margin + (tile % new_cols) * (tw + spacing)
        ny = margin + (tile // new_cols) * (th + spacing)
        box = (ox - pad_l, oy - pad_l, ox + tw + pad_r, oy + th + pad_r)
        box = (max(0, box[0]), max(0, box[1]), min(sheet.width, box[2]), min(sheet.height, box[3]))
        out.alpha_composite(sheet.crop(box), (nx - (ox - box[0]), ny - (oy - box[1])))
    out.save(src)

    text = open(tsx_path, encoding='utf-8').read()
    text = re.sub(r'(<tileset\b[^>]*\bcolumns=")\d+(")', rf'\g<1>{new_cols}\2', text, count=1)
    text = re.sub(r'(<image\b[^>]*\bwidth=")\d+(")', rf'\g<1>{new_w}\2', text, count=1)
    text = re.sub(r'(<image\b[^>]*\bheight=")\d+(")', rf'\g<1>{new_h}\2', text, count=1)
    open(tsx_path, 'w', encoding='utf-8', newline='').write(text)
    print(f'{os.path.relpath(tsx_path, ROOT)}: {cols} -> {new_cols} columns, '
          f'{sheet.width}x{sheet.height} -> {new_w}x{new_h}')
    return True


def main():
    changed = 0
    for tsx in sorted(glob.glob(os.path.join(ROOT, 'assets', 'maps', '**', '*.tsx'), recursive=True)):
        if reshape(tsx):
            changed += 1
    print(f'{changed} tileset(s) reshaped')


if __name__ == '__main__':
    main()
