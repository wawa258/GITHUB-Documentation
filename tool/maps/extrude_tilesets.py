"""Pads every tileset the maps draw with, so no thin lines show between tiles.

The game packs each tileset picture into one texture and draws the map
zoomed in. When tiles sit edge to edge in the picture, the GPU sometimes
samples one pixel of the neighbouring tile at a tile's border, which shows as
thin lines in the ground, walls and trees (most visible while walking). The
fix is "extrusion": each tile gets a 1 px border that repeats its own edge
pixels, so whatever is sampled there is the tile's own colour.

For each tileset a map's tile layers draw from that has no margin or spacing
yet, this writes `<picture>_extruded.png` next to the original and points the
.tsx at it with margin="1" spacing="2". Tile ids do not change: maps keep
working unchanged in the game and in Tiled (the original picture is kept).

Run from the project folder after adding a tileset in Tiled:
    python tool/maps/extrude_tilesets.py
Tilesets that already have a margin or spacing are left alone, so running it
again does nothing. Then run test/map_atlas_size_test.dart.
"""

from __future__ import annotations

import glob
import os
import re
import xml.etree.ElementTree as ET

from PIL import Image

ROOT = os.path.normpath(os.path.join(os.path.dirname(__file__), '..', '..'))
MAPS = os.path.join(ROOT, 'assets', 'maps')
MARGIN, SPACING = 1, 2
# A sheet taller than this is laid out in more columns (tile ids are kept:
# tile N goes to column N % columns), so a map's sheets still pack into one
# 4096 x 4096 atlas.
MAX_HEIGHT = 2048

# The same names RoomGame swaps in when it opens a map.
SOURCE_ALIASES = {
    '[Base]BaseChip_pipo.tsx': 'tilesets/base_chip.tsx',
    'tilesets/Female 06-2.tsx': 'tilesets/task_room_female.tsx',
    '../../../OfficeComputer_Carpet_pipo_style.tsx': 'tilesets/task_room_office.tsx',
    'Teacher fmale 04.tsx': 'tilesets/Teacher fmale 04.tsx',
    'town_tileset (1).tsx': 'tilesets/town_tileset_1.tsx',
}


def used_tilesets(tmx_path: str) -> set[str]:
    """The .tsx files whose tiles the map's tile layers draw."""
    root = ET.parse(tmx_path).getroot()
    gids = set()
    for layer in root.iter('layer'):
        data = layer.find('data')
        if data is None or data.get('encoding') != 'csv' or not data.text:
            continue
        for value in data.text.replace('\n', '').split(','):
            if value.strip():
                gid = int(value) & 0x1FFFFFFF
                if gid:
                    gids.add(gid)
    tilesets = root.findall('tileset')
    firsts = sorted(int(t.get('firstgid')) for t in tilesets)
    used = set()
    for tileset in tilesets:
        source = tileset.get('source')
        if not source:
            continue
        first = int(tileset.get('firstgid'))
        nxt = min([f for f in firsts if f > first], default=1 << 31)
        if any(first <= g < nxt for g in gids):
            path = os.path.join(MAPS, SOURCE_ALIASES.get(source, source))
            used.add(os.path.normpath(path))
    return used


def extrude(tsx_path: str) -> bool:
    root = ET.parse(tsx_path).getroot()
    image = root.find('image')
    if image is None:
        return False  # a collection of separate pictures
    if int(root.get('margin', 0)) or int(root.get('spacing', 0)):
        return False  # already padded
    tw, th = int(root.get('tilewidth')), int(root.get('tileheight'))
    src_rel = image.get('source')
    src = os.path.normpath(os.path.join(os.path.dirname(tsx_path), src_rel))
    if not os.path.exists(src):
        print(f'skipped {os.path.relpath(tsx_path, ROOT)}: no picture {src_rel}')
        return False
    sheet = Image.open(src).convert('RGBA')
    cols = int(root.get('columns') or sheet.width // tw)
    rows = sheet.height // th
    count = int(root.get('tilecount') or cols * rows)

    def size(columns):
        rows = -(-count // columns)
        return (2 * MARGIN + columns * tw + (columns - 1) * SPACING,
                2 * MARGIN + rows * th + (rows - 1) * SPACING)

    new_cols = cols
    while size(new_cols)[1] > MAX_HEIGHT and size(new_cols * 2)[0] <= MAX_HEIGHT * 2:
        new_cols *= 2
    new_w, new_h = size(new_cols)
    out = Image.new('RGBA', (new_w, new_h), (0, 0, 0, 0))
    for tile in range(count):
        c, r = tile % cols, tile // cols
        box = (c * tw, r * th, c * tw + tw, r * th + th)
        if box[2] > sheet.width or box[3] > sheet.height:
            continue
        piece = sheet.crop(box)
        x = MARGIN + (tile % new_cols) * (tw + SPACING)
        y = MARGIN + (tile // new_cols) * (th + SPACING)
        # The 1 px border: the tile's own edge pixels, repeated outward.
        out.paste(piece.crop((0, 0, tw, 1)), (x, y - 1))
        out.paste(piece.crop((0, th - 1, tw, th)), (x, y + th))
        out.paste(piece.crop((0, 0, 1, th)), (x - 1, y))
        out.paste(piece.crop((tw - 1, 0, tw, th)), (x + tw, y))
        out.putpixel((x - 1, y - 1), piece.getpixel((0, 0)))
        out.putpixel((x + tw, y - 1), piece.getpixel((tw - 1, 0)))
        out.putpixel((x - 1, y + th), piece.getpixel((0, th - 1)))
        out.putpixel((x + tw, y + th), piece.getpixel((tw - 1, th - 1)))
        out.paste(piece, (x, y))

    stem, ext = os.path.splitext(src_rel)
    new_rel = f'{stem}_extruded{ext}'
    out.save(os.path.normpath(os.path.join(os.path.dirname(tsx_path), new_rel)))

    text = open(tsx_path, encoding='utf-8').read()
    text = re.sub(
        r'<tileset\b([^>]*?)\s*(/?)>',
        lambda m: f'<tileset{m.group(1)} spacing="{SPACING}" margin="{MARGIN}"{m.group(2)}>',
        text, count=1,
    )
    if re.search(r'<tileset\b[^>]*\bcolumns="', text):
        text = re.sub(r'(<tileset\b[^>]*\bcolumns=")\d+(")', rf'\g<1>{new_cols}\2', text, count=1)
    else:
        text = re.sub(r'(<tileset\b[^>]*?)(\s*/?>)', rf'\g<1> columns="{new_cols}"\2', text, count=1)
    text = text.replace(f'source="{src_rel}"', f'source="{new_rel}"', 1)
    text = re.sub(r'(<image\b[^>]*\bwidth=")\d+(")', rf'\g<1>{new_w}\2', text, count=1)
    text = re.sub(r'(<image\b[^>]*\bheight=")\d+(")', rf'\g<1>{new_h}\2', text, count=1)
    open(tsx_path, 'w', encoding='utf-8', newline='').write(text)
    print(f'{os.path.relpath(tsx_path, ROOT)}: {sheet.width}x{sheet.height} '
          f'-> {new_w}x{new_h}, {new_cols} columns ({new_rel})')
    return True


def main():
    tilesets = set()
    for tmx in sorted(glob.glob(os.path.join(MAPS, '*.tmx'))):
        if 'backup' in os.path.basename(tmx):
            continue
        tilesets |= used_tilesets(tmx)
    changed = sum(extrude(tsx) for tsx in sorted(tilesets) if os.path.exists(tsx))
    print(f'{changed} tileset(s) extruded')


if __name__ == '__main__':
    main()
