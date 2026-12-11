"""Renders Codenect's ending cutscene: an airplane taking off from the town
airport at night, in the same pixel-art style as the bus intro video
(assets/videos/town_bus_night_drive_sound.mp4): starry sky, full moon,
glowing lamps.

The scenery follows the game's airport map (assets/maps/Airport_map.tmx):
the blue-roofed terminal with its AIRPORT sign and white control tower, the
cargo and fence by the apron, the runway with grass edges and yellow lights,
pine forest all around, and the small town up on the ridge behind it (hotel,
purple town hall, water tower, houses). There is no big city.

The player's words are NOT drawn into the video: the game shows them on top
(with the player's own character and name), timed by `endingCaptions` in
lib/data/ending_cutscene_data.dart.

Run from the project folder (needs numpy, Pillow and an ffmpeg executable):

    python tool/video/make_ending_video.py --ffmpeg path/to/ffmpeg

Writes assets/videos/airport_night_takeoff.mp4 (1920x1080, 30 fps, H.264,
AAC 48 kHz stereo) like the bus video.
"""

from __future__ import annotations

import argparse
import math
import os
import subprocess
import tempfile
import wave

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

W, H = 480, 270          # pixel-art canvas
SCALE = 4                # -> 1920 x 1080
FPS = 30
DURATION = 32.0
FRAMES = int(DURATION * FPS)
WORLD_W = 1500           # width of the ground / city layers (camera pans)
RUNWAY_Y = 222           # plane wheels rest here
ROOT = os.path.join(os.path.dirname(__file__), '..', '..')
OUT = os.path.join(ROOT, 'assets', 'videos', 'airport_night_takeoff.mp4')

rng = np.random.default_rng(2024)


def rgba(hex_, a=255):
    hex_ = hex_.lstrip('#')
    return tuple(int(hex_[i:i + 2], 16) for i in (0, 2, 4)) + (a,)


def smooth(t):
    t = min(1.0, max(0.0, t))
    return t * t * (3 - 2 * t)


# ------------------------------------------------------------------ timeline
#  0 -  9 s  the plane taxis onto the runway (camera still)
#  9 - 11 s  it waits at the start, engines spooling up
# 11 - 19 s  take-off roll, camera follows, lift-off at ~16.5 s
# 19 - 27 s  climbs over the city and across the moon
# 27 - 32 s  a blinking light among the stars; fade out

def plane_state(t):
    """World x, y (wheels), pitch angle in degrees, scale."""
    if t < 9:
        x = -110 + 180 * smooth(t / 9)
        return x, RUNWAY_Y, 0.0, 1.0
    if t < 11:
        return 70, RUNWAY_Y, 0.0, 1.0
    if t < 19:
        u = t - 11
        x = 70 + 9 * u * u + 4 * u          # accelerating
        lift = max(0.0, t - 16.5)
        y = RUNWAY_Y - 4.5 * lift * lift - 6 * lift
        pitch = 11 * smooth((t - 16.0) / 1.5)
        return x, y, pitch, 1.0
    # climbing away: we keep it in screen space below (see frame()).
    return None


def camera_x(t):
    """Left edge of the view in world pixels."""
    if t < 11:
        return 0.0
    if t < 19:
        x, _, _, _ = plane_state(t)
        target = x - 150
        return max(0.0, target)
    # After lift-off the camera glides to a stop instead of halting.
    x19, _, _, _ = plane_state(18.999)
    speed = 18 * (19 - 11) + 4            # d/dt of the take-off roll at 19 s
    k = 1.2
    return max(0.0, x19 - 150) + speed * (1 - math.exp(-(t - 19) * k)) / k


# ------------------------------------------------------------------ layers

def make_sky():
    img = Image.new('RGBA', (W, H))
    top = np.array(rgba('#070a22')[:3], float)
    mid = np.array(rgba('#1a1640')[:3], float)
    low = np.array(rgba('#4a2552')[:3], float)
    arr = np.zeros((H, W, 4), np.uint8)
    for y in range(H):
        if y < 110:
            c = top + (mid - top) * (y / 110)
        else:
            c = mid + (low - mid) * min(1, (y - 110) / 50)
        # Banded like pixel art: quantise.
        c = (c // 3) * 3
        arr[y, :, :3] = c
        arr[y, :, 3] = 255
    return Image.fromarray(arr, 'RGBA')


STARS = [(int(rng.integers(0, W)), int(rng.integers(0, 150)),
          float(rng.uniform(0, 6.28)), int(rng.integers(0, 4))) for _ in range(230)]


def draw_stars(img, t, shift):
    px = img.load()
    for x, y, phase, kind in STARS:
        sx = int(x - shift) % W
        b = 0.55 + 0.45 * math.sin(t * (1.3 + kind * 0.4) + phase)
        c = int(150 + 105 * b)
        col = (c, c, min(255, c + 20), 255) if kind else (255, 240, 200, 255)
        px[sx, y] = col
        if kind == 0 and b > 0.85 and 0 < sx < W - 1:
            dim = (c // 2, c // 2, c // 2 + 10, 255)
            px[sx - 1, y] = dim
            px[sx + 1, y] = dim


MOON_C = (380, 58)
MOON_R = 15


def make_moon():
    size = 90
    glow = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(glow)
    c = size // 2
    d.ellipse([c - 30, c - 30, c + 30, c + 30], fill=(255, 240, 200, 60))
    glow = glow.filter(ImageFilter.GaussianBlur(9))
    moon = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(moon)
    d.ellipse([c - MOON_R, c - MOON_R, c + MOON_R, c + MOON_R], fill=rgba('#f3ecc8'))
    for (dx, dy, r) in [(-6, -4, 4), (5, 3, 3), (-1, 8, 2), (7, -7, 2)]:
        d.ellipse([c + dx - r, c + dy - r, c + dx + r, c + dy + r], fill=rgba('#ddd3a6'))
    return Image.alpha_composite(glow, moon)


# Moonlight: everything that does not give off light is drawn in the game's
# daytime colours and then darkened and cooled with this tint, so the
# buildings keep the map's look (blue roofs, purple town hall, red hotel).
NIGHT = np.array([0.34, 0.40, 0.62])


def night(img):
    arr = np.array(img).astype(float)
    arr[:, :, :3] *= NIGHT
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), 'RGBA')


def bake_glow(lights, radius, strength):
    """Lit windows and lamps get a soft halo around them."""
    halo = lights.filter(ImageFilter.GaussianBlur(radius))
    arr = np.array(halo).astype(float)
    arr[:, :, 3] = np.clip(arr[:, :, 3] * strength, 0, 255)
    halo = Image.fromarray(arr.astype(np.uint8), 'RGBA')
    return Image.alpha_composite(halo, lights)


def pine(d, x, base, h, color, dark=None, trunk='#5a3a22'):
    """A pine like the map's: stacked triangles on a short trunk."""
    w = max(4, int(h * 0.55))
    d.rectangle([x - 1, base - 3, x + 1, base], fill=rgba(trunk))
    tiers = 3
    for i in range(tiers):
        top = base - h + i * h // 4
        bot = base - 3 - (tiers - 1 - i) * h // 6
        half = w // 2 - (tiers - 1 - i) * w // 8
        d.polygon([(x, top), (x + half, bot), (x - half, bot)], fill=color)
        if dark:
            d.polygon([(x, top), (x + half, bot), (x + 1, bot)], fill=dark)


def round_tree(d, x, base, r, color, dark):
    d.rectangle([x - 1, base - 4, x + 1, base], fill=rgba('#5a3a22'))
    d.ellipse([x - r, base - 4 - 2 * r, x + r, base - 4], fill=color)
    d.ellipse([x, base - 4 - r, x + r, base - 4], fill=dark)


def windows(d, lit, x0, x1, y0, y1, step_x=5, step_y=6, w=2, h=3, chance=0.75,
            frame=None, glass=('#ffd98a', '#ffe9a8', '#ffcf70')):
    for wy in range(y0, y1 - h + 1, step_y):
        for wx in range(x0, x1 - w + 1, step_x):
            if frame:
                d.rectangle([wx - 1, wy - 1, wx + w, wy + h], fill=frame)
            if rng.random() < chance:
                lit.rectangle([wx, wy, wx + w - 1, wy + h - 1], fill=rgba(rng.choice(glass)))
            else:
                d.rectangle([wx, wy, wx + w - 1, wy + h - 1], fill=rgba('#3a4a6a'))


def house(d, lit, x, base, w, h, roof, wall='#efe6d2', chimney=True):
    """A small house with a pitched roof (red / blue / purple, as in town)."""
    top = base - h
    d.rectangle([x, top, x + w, base], fill=rgba(wall))
    d.rectangle([x, base - 2, x + w, base], fill=rgba('#b9ad95'))
    rh = max(5, w // 3)
    d.polygon([(x - 2, top + 1), (x + w // 2, top - rh), (x + w + 2, top + 1)], fill=rgba(roof))
    d.line([(x - 2, top + 1), (x + w + 2, top + 1)], fill=rgba('#3a2a30'))
    if chimney:
        d.rectangle([x + w - 5, top - rh + 1, x + w - 3, top - rh // 2], fill=rgba('#8a5a4a'))
    door = x + w // 2 - 1
    d.rectangle([door, base - 6, door + 2, base - 1], fill=rgba('#6b4426'))
    windows(d, lit, x + 2, door - 1, top + 3, base - 3, step_x=4, step_y=5, w=2, h=2)
    windows(d, lit, door + 4, x + w - 1, top + 3, base - 3, step_x=4, step_y=5, w=2, h=2)


def town_hall(d, lit, x, base):
    """Purple roofs, a central gable with a gold star and a flag on top."""
    w, h = 52, 22
    top = base - h
    d.rectangle([x, top, x + w, base], fill=rgba('#efe6d2'))
    d.polygon([(x - 3, top + 1), (x + 4, top - 7), (x + w - 4, top - 7), (x + w + 3, top + 1)],
              fill=rgba('#8b4fd6'))
    cx = x + w // 2
    d.polygon([(cx - 11, top + 1), (cx, top - 15), (cx + 11, top + 1)], fill=rgba('#a35cf0'))
    d.rectangle([cx - 7, top - 3, cx + 7, top + 2], fill=rgba('#efe6d2'))
    d.ellipse([cx - 3, top - 9, cx + 3, top - 3], fill=rgba('#ffcc33'))
    d.line([(cx, top - 15), (cx, top - 25)], fill=rgba('#b8bcc8'))
    d.rectangle([cx + 1, top - 25, cx + 7, top - 21], fill=rgba('#8b4fd6'))
    d.rectangle([cx - 4, base - 8, cx + 4, base], fill=rgba('#6b4426'))
    d.rectangle([cx - 7, base - 1, cx + 7, base], fill=rgba('#b9ad95'))
    windows(d, lit, x + 3, cx - 9, top + 4, base - 2, step_x=5, step_y=7, w=3, h=4, chance=0.85,
            frame=rgba('#5a78c8'))
    windows(d, lit, cx + 9, x + w - 2, top + 4, base - 2, step_x=5, step_y=7, w=3, h=4, chance=0.85,
            frame=rgba('#5a78c8'))
    return (cx, top - 25)


def water_tower(d, lit, x, base):
    """Blue tank on steel legs, next to a little blue house (water station)."""
    house(d, lit, x - 26, base, 22, 13, '#3a7be0', chimney=False)
    for lx in (x, x + 14):
        d.line([(lx, base), (lx + (3 if lx == x else -3), base - 22)], fill=rgba('#c8ccd6'))
    d.line([(x + 2, base - 8), (x + 12, base - 16)], fill=rgba('#c8ccd6'))
    d.line([(x + 2, base - 16), (x + 12, base - 8)], fill=rgba('#c8ccd6'))
    d.rounded_rectangle([x - 1, base - 34, x + 15, base - 21], radius=3, fill=rgba('#3a8de8'))
    d.ellipse([x - 1, base - 37, x + 15, base - 31], fill=rgba('#5aa8f5'))
    return (x + 7, base - 37)


def hotel(d, lit, x, base):
    w, h = 34, 24
    top = base - h
    d.rectangle([x, top, x + w, base], fill=rgba('#f1ead8'))
    d.polygon([(x - 2, top + 1), (x + 3, top - 6), (x + w - 3, top - 6), (x + w + 2, top + 1)],
              fill=rgba('#d8393b'))
    d.rectangle([x + 8, top - 2, x + w - 8, top + 4], fill=rgba('#d8393b'))
    draw_pixel_text(d, 'HOTEL', x + 8, top - 1, rgba('#ffffff'), px=1, gap=4)
    d.rectangle([x + 12, base - 7, x + w - 12, base - 5], fill=rgba('#d8393b'))
    d.rectangle([x + 14, base - 5, x + w - 14, base], fill=rgba('#6b4426'))
    windows(d, lit, x + 3, x + w - 2, top + 6, base - 8, step_x=5, step_y=6, w=3, h=3, chance=0.8,
            frame=rgba('#5a78c8'))


def school(d, lit, x, base):
    """Blue roofs and a clock gable, like the school in town."""
    w, h = 44, 18
    top = base - h
    d.rectangle([x, top, x + w, base], fill=rgba('#efe6d2'))
    d.polygon([(x - 2, top + 1), (x + 3, top - 5), (x + w - 3, top - 5), (x + w + 2, top + 1)],
              fill=rgba('#2f6fd6'))
    cx = x + w // 2
    d.polygon([(cx - 8, top + 1), (cx, top - 13), (cx + 8, top + 1)], fill=rgba('#3a7be0'))
    d.ellipse([cx - 3, top - 7, cx + 3, top - 1], fill=rgba('#ffffff'))
    d.line([(cx, top - 6), (cx, top - 4), (cx + 2, top - 4)], fill=rgba('#333344'))
    d.rectangle([cx - 3, base - 6, cx + 3, base], fill=rgba('#2f6fd6'))
    windows(d, lit, x + 3, cx - 5, top + 3, base - 2, step_x=5, step_y=6, w=3, h=3, chance=0.6,
            frame=rgba('#5a78c8'))
    windows(d, lit, cx + 6, x + w - 2, top + 3, base - 2, step_x=5, step_y=6, w=3, h=3, chance=0.6,
            frame=rgba('#5a78c8'))


def lamp(d, lit, x, base):
    d.line([(x, base), (x, base - 9)], fill=rgba('#3a3f4a'))
    d.line([(x, base - 9), (x + 2, base - 9)], fill=rgba('#3a3f4a'))
    lit.rectangle([x + 1, base - 9, x + 2, base - 8], fill=rgba('#ffe7a0'))


def make_hills():
    """Far rolling hills with pine forest on them (the map is ringed by pines)."""
    img = Image.new('RGBA', (W + 200, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    xs = np.arange(W + 200)
    far = 128 + 6 * np.sin(xs / 37.0) + 4 * np.sin(xs / 13.0 + 1.3)
    for x in xs:
        d.line([(x, int(far[x])), (x, H)], fill=rgba('#1a2a34'))
    x = 0
    while x < W + 200:
        h = int(rng.integers(7, 13))
        pine(d, x, int(far[min(x, W + 199)]) + 4, h, rgba('#17262f'), trunk='#17262f')
        x += int(rng.integers(4, 9))
    return img


TOWN_BASE = 146          # where the town's buildings stand, on the ridge
CLIFF_BOT = 170


def make_town():
    """The town up on the ridge behind the airport, with its cliff face."""
    base = Image.new('RGBA', (WORLD_W, H), (0, 0, 0, 0))
    lights = Image.new('RGBA', (WORLD_W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(base)
    lit = ImageDraw.Draw(lights)
    # Trees behind the houses.
    x = 0
    while x < WORLD_W:
        if rng.random() < 0.5:
            pine(d, x, TOWN_BASE, int(rng.integers(12, 20)), rgba('#2f8a4a'), rgba('#246e3a'))
        else:
            round_tree(d, x, TOWN_BASE, int(rng.integers(5, 8)), rgba('#3fa04a'), rgba('#2f8038'))
        x += int(rng.integers(6, 14))
    # Grass on top of the ridge and the brown cliff face below it.
    d.rectangle([0, TOWN_BASE, WORLD_W, TOWN_BASE + 3], fill=rgba('#7cc242'))
    d.rectangle([0, TOWN_BASE + 3, WORLD_W, CLIFF_BOT], fill=rgba('#8a6a3e'))
    for cx in range(0, WORLD_W, 3):
        shade = rgba('#6e5230') if (cx // 3) % 2 else rgba('#9a7a48')
        top = TOWN_BASE + 4 + int(rng.integers(0, 3))
        d.line([(cx, top), (cx, CLIFF_BOT - int(rng.integers(0, 4)))], fill=shade)
    d.rectangle([0, CLIFF_BOT - 2, WORLD_W, CLIFF_BOT], fill=rgba('#5e4428'))

    beacons = []
    # Landmarks where the camera sees them; ordinary houses fill the rest.
    hotel(d, lit, 40, TOWN_BASE)
    lamp(d, lit, 80, TOWN_BASE)
    house(d, lit, 92, TOWN_BASE, 22, 14, '#d8393b')
    beacons.append(water_tower(d, lit, 150, TOWN_BASE))
    lamp(d, lit, 172, TOWN_BASE)
    house(d, lit, 182, TOWN_BASE, 20, 13, '#3a7be0')
    beacons.append(town_hall(d, lit, 214, TOWN_BASE))
    lamp(d, lit, 272, TOWN_BASE)
    house(d, lit, 282, TOWN_BASE, 24, 14, '#d8393b')
    house(d, lit, 314, TOWN_BASE, 20, 12, '#8b4fd6')
    school(d, lit, 346, TOWN_BASE)
    lamp(d, lit, 396, TOWN_BASE)
    x = 410
    roofs = ['#d8393b', '#3a7be0', '#8b4fd6', '#3a7be0', '#d8393b']
    while x < WORLD_W - 30:
        if rng.random() < 0.7:
            w = int(rng.integers(18, 26))
            house(d, lit, x, TOWN_BASE, w, int(rng.integers(11, 16)), rng.choice(roofs))
            x += w + int(rng.integers(6, 16))
        else:
            lamp(d, lit, x + 4, TOWN_BASE)
            x += int(rng.integers(14, 28))
    town = night(base)
    town = Image.alpha_composite(town, bake_glow(lights, 2.5, 2.2))
    return town, beacons


def make_forest():
    """Pines between the ridge and the airfield (nearer, so it moves faster)."""
    img = Image.new('RGBA', (WORLD_W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    x = 0
    while x < WORLD_W:
        pine(d, x, 192 + int(rng.integers(0, 3)), int(rng.integers(18, 30)),
             rgba('#2a7a48'), rgba('#1f6038'))
        x += int(rng.integers(7, 13))
    return night(img)


def make_ground():
    """Grass, the apron with the terminal, tower, cargo and fence, the runway
    with its grass edges, and pines in the foreground."""
    img = Image.new('RGBA', (WORLD_W, H), (0, 0, 0, 0))
    lights = Image.new('RGBA', (WORLD_W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    lit = ImageDraw.Draw(lights)
    # Grass field with a little texture.
    d.rectangle([0, 186, WORLD_W, H], fill=rgba('#6cb83c'))
    for _ in range(1800):
        gx, gy = int(rng.integers(0, WORLD_W)), int(rng.integers(186, H))
        d.point((gx, gy), fill=rgba(rng.choice(['#5aa032', '#7ccb48'])))
    # Apron: grey paving in front of the terminal.
    d.rectangle([0, 186, 300, 204], fill=rgba('#8f939c'))
    for py in range(188, 204, 4):
        d.line([(0, py), (300, py)], fill=rgba('#7d818a'))
        for px in range((py // 4) % 2 * 4, 300, 8):
            d.line([(px, py), (px, py + 3)], fill=rgba('#7d818a'))
    # Control tower (left of the terminal, like on the map): white column,
    # blue glass cab, red light on the mast.
    tx = 14
    d.rectangle([tx - 4, 126, tx + 4, 194], fill=rgba('#e8ecf4'))
    d.rectangle([tx + 2, 126, tx + 4, 194], fill=rgba('#c4cad8'))
    d.rectangle([tx - 9, 122, tx + 9, 127], fill=rgba('#e8ecf4'))
    d.rectangle([tx - 8, 113, tx + 8, 121], fill=rgba('#2f6fd6'))
    lit.rectangle([tx - 7, 114, tx + 7, 120], fill=rgba('#9fe0ff'))
    d.polygon([(tx - 9, 113), (tx, 106), (tx + 9, 113)], fill=rgba('#e8ecf4'))
    d.line([(tx, 106), (tx, 100)], fill=rgba('#c4cad8'))
    # Terminal: white walls, blue roof, a raised centre with the AIRPORT sign.
    x0, x1, top, base = 32, 196, 160, 194
    d.rectangle([x0, top, x1, base], fill=rgba('#f2f4f8'))
    d.rectangle([x0 - 2, top - 6, x1 + 2, top], fill=rgba('#2f6fd6'))
    d.rectangle([x0 - 2, top - 7, x1 + 2, top - 6], fill=rgba('#5aa0f5'))
    cx = (x0 + x1) // 2
    d.rounded_rectangle([cx - 36, top - 22, cx + 36, top + 4], radius=6, fill=rgba('#2f6fd6'))
    d.rounded_rectangle([cx - 36, top - 22, cx + 36, top - 17], radius=3, fill=rgba('#5aa0f5'))
    d.rectangle([cx - 30, top - 14, cx + 30, top - 3], fill=rgba('#f2f4f8'))
    d.rectangle([cx - 29, top - 13, cx + 29, top - 4], fill=rgba('#1f5cc4'))
    lit.rectangle([cx - 29, top - 13, cx + 29, top - 4], fill=rgba('#2f74e8'))
    draw_pixel_text(lit, 'AIRPORT', cx - 20, top - 11, rgba('#ffffff'), px=1, gap=6)
    lit.polygon([(cx - 27, top - 8), (cx - 23, top - 10), (cx - 22, top - 8), (cx - 23, top - 6)],
                fill=rgba('#ffffff'))
    # Big glass windows, lit from inside, and the doors.
    for wx in range(x0 + 4, x1 - 8, 12):
        if cx - 10 <= wx <= cx + 4:
            continue
        d.rectangle([wx - 1, top + 5, wx + 9, base - 6], fill=rgba('#c4cad8'))
        lit.rectangle([wx, top + 6, wx + 8, base - 7], fill=rgba('#bfe8ff'))
        lit.line([(wx + 4, top + 6), (wx + 4, base - 7)], fill=rgba('#8fc8f0'))
    d.rectangle([cx - 8, base - 16, cx + 8, base], fill=rgba('#c4cad8'))
    lit.rectangle([cx - 7, base - 15, cx + 7, base], fill=rgba('#7fc4ff'))
    lit.line([(cx, base - 15), (cx, base)], fill=rgba('#4f9ae0'))
    # Jet bridge on the right.
    d.rectangle([x1, top + 4, x1 + 14, top + 12], fill=rgba('#c4cad8'))
    d.rectangle([x1 + 12, top + 12, x1 + 14, base], fill=rgba('#9aa0b0'))
    # Hedges with flowers along the front.
    for bx in range(x0 - 4, x1 + 4, 7):
        if cx - 12 < bx < cx + 10:
            continue
        d.ellipse([bx, base - 4, bx + 7, base + 2], fill=rgba('#3fa04a'))
        if rng.random() < 0.6:
            d.point((bx + 3, base - 2), fill=rgba(rng.choice(['#ff8ab8', '#ffffff', '#ffd23a'])))
    # Cargo on the apron: barrels, crates and sacks.
    for i in range(3):
        bx = 214 + i * 7
        d.rounded_rectangle([bx, 186, bx + 6, 196], radius=2, fill=rgba('#7a4a2a'))
        d.line([(bx, 189), (bx + 6, 189)], fill=rgba('#4a2c18'))
        d.line([(bx, 193), (bx + 6, 193)], fill=rgba('#4a2c18'))
    for i in range(2):
        bx = 240 + i * 12
        d.rectangle([bx, 184, bx + 10, 196], fill=rgba('#c8a064'))
        d.rectangle([bx, 184, bx + 10, 185], fill=rgba('#e0bc80'))
        d.line([(bx, 184), (bx + 10, 196)], fill=rgba('#9a7444'))
    for i in range(3):
        bx = 268 + i * 9
        d.ellipse([bx, 189, bx + 9, 197], fill=rgba('#e2d4b4'))
        d.ellipse([bx + 2, 185, bx + 7, 192], fill=rgba('#efe4c8'))
    # Iron fence between the apron and the runway.
    d.line([(0, 198), (300, 198)], fill=rgba('#2a2f3a'))
    d.line([(0, 202), (300, 202)], fill=rgba('#2a2f3a'))
    for fx in range(0, 302, 3):
        d.line([(fx, 196), (fx, 203)], fill=rgba('#2a2f3a'))
    # Runway (same place as before: the wheels roll on y = RUNWAY_Y).
    d.rectangle([0, 205, WORLD_W, 238], fill=rgba('#5a5e6a'))
    d.rectangle([0, 206, WORLD_W, 207], fill=rgba('#e8e8ee'))
    d.rectangle([0, 236, WORLD_W, 237], fill=rgba('#e8e8ee'))
    for x in range(0, WORLD_W, 24):
        d.rectangle([x, 221, x + 12, 222], fill=rgba('#f4f4f8'))
    for i in range(6):
        d.rectangle([30, 210 + i * 4, 46, 211 + i * 4], fill=rgba('#f4f4f8'))
    # The painted aeroplane in the middle of the runway, as on the map.
    px, py = 760, 221
    d.rectangle([px - 10, py - 1, px + 10, py + 1], fill=rgba('#f4f4f8'))
    # Nose to the right (the way the plane takes off), wings swept back.
    d.polygon([(px + 10, py - 1), (px + 12, py), (px + 10, py + 1)], fill=rgba('#f4f4f8'))
    d.polygon([(px + 3, py - 1), (px - 1, py - 9), (px - 4, py - 9), (px - 3, py - 1)], fill=rgba('#f4f4f8'))
    d.polygon([(px + 3, py + 1), (px - 1, py + 9), (px - 4, py + 9), (px - 3, py + 1)], fill=rgba('#f4f4f8'))
    d.polygon([(px - 7, py - 1), (px - 9, py - 5), (px - 11, py - 5), (px - 11, py + 5), (px - 9, py + 5),
               (px - 7, py + 1)], fill=rgba('#f4f4f8'))
    arr = np.array(img)
    noise = rng.integers(-5, 6, (33, WORLD_W))
    for ch in range(3):
        band = arr[205:238, :, ch].astype(int) + noise
        arr[205:238, :, ch] = np.clip(band, 0, 255)
    img = Image.fromarray(arr, 'RGBA')
    d = ImageDraw.Draw(img)
    # Green edges with little hedges, like the runway on the map.
    d.rectangle([0, 203, WORLD_W, 204], fill=rgba('#7ccb48'))
    d.rectangle([0, 239, WORLD_W, 241], fill=rgba('#7ccb48'))
    # Foreground pines (dark, the camera is looking past them).
    x = -6
    while x < WORLD_W:
        pine(d, x, H + 4, int(rng.integers(14, 24)), rgba('#1f5a30'), rgba('#184a28'))
        x += int(rng.integers(8, 15))
    ground = night(img)
    ground = Image.alpha_composite(ground, bake_glow(lights, 2.0, 1.6))
    return ground


FONT = {
    'A': ['010', '101', '111', '101', '101'], 'I': ['111', '010', '010', '010', '111'],
    'R': ['110', '101', '110', '101', '101'], 'P': ['110', '101', '110', '100', '100'],
    'O': ['010', '101', '101', '101', '010'], 'T': ['111', '010', '010', '010', '010'],
    'H': ['101', '101', '111', '101', '101'], 'E': ['111', '100', '110', '100', '111'],
    'L': ['100', '100', '100', '100', '111'],
}


def draw_pixel_text(d, text, x, y, color, px=2, gap=8):
    for ch in text:
        rows = FONT[ch]
        for ry, row in enumerate(rows):
            for rx, bit in enumerate(row):
                if bit == '1':
                    d.rectangle([x + rx * px, y + ry * px, x + rx * px + px - 1, y + ry * px + px - 1],
                                fill=color)
        x += gap


RUNWAY_LIGHTS = [(x, y) for x in range(8, WORLD_W, 20) for y in (204, 240)]
THRESHOLD_LIGHTS = [(26, y) for y in range(209, 236, 5)]
TOWER_BEACON = (14, 99)


def make_glow(radius, color, alpha):
    size = radius * 4
    g = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(g)
    c = size // 2
    d.ellipse([c - radius, c - radius, c + radius, c + radius], fill=color[:3] + (alpha,))
    return g.filter(ImageFilter.GaussianBlur(radius / 2))


GLOW_SMALL_BLUE = make_glow(3, rgba('#9fd8ff'), 150)
GLOW_SMALL_WARM = make_glow(3, rgba('#ffe7a0'), 150)
GLOW_RED = make_glow(4, rgba('#ff3b3b'), 200)
GLOW_GREEN = make_glow(4, rgba('#3bff8a'), 200)
GLOW_WHITE = make_glow(5, rgba('#ffffff'), 230)


def paste_glow(img, glow, x, y):
    img.alpha_composite(glow, (int(x - glow.width / 2), int(y - glow.height / 2)))


# ------------------------------------------------------------------ plane

def make_plane():
    """Side view facing right, ~84 x 30 px, Codenect purple and gold."""
    pw, ph = 96, 40
    img = Image.new('RGBA', (pw, ph), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    body = rgba('#eef0f7')
    shade = rgba('#c4c8d8')
    purple = rgba('#8f6bff')
    gold = rgba('#ffc933')
    # Tail fin.
    d.polygon([(8, 6), (20, 6), (30, 22), (14, 22)], fill=purple)
    d.polygon([(10, 8), (16, 8), (22, 16), (15, 16)], fill=gold)
    # Fuselage.
    d.rounded_rectangle([10, 20, 86, 31], radius=5, fill=body)
    d.polygon([(80, 20), (92, 24), (93, 27), (86, 31), (80, 31)], fill=body)
    d.rectangle([12, 28, 84, 31], fill=shade)
    d.rectangle([12, 25, 86, 26], fill=purple)
    # Cockpit and windows (lit).
    d.polygon([(84, 21), (90, 24), (84, 24)], fill=rgba('#2b3a66'))
    for wx in range(26, 80, 4):
        d.rectangle([wx, 22, wx + 1, 23], fill=rgba('#ffe08a'))
    # Door.
    d.rectangle([74, 21, 76, 27], fill=shade)
    # Wing and engine.
    d.polygon([(40, 28), (62, 28), (52, 36), (34, 36)], fill=shade)
    d.rounded_rectangle([46, 31, 60, 36], radius=2, fill=rgba('#9aa0b8'))
    d.rectangle([58, 32, 60, 35], fill=rgba('#5a607a'))
    # Tailplane.
    d.polygon([(10, 22), (24, 22), (20, 26), (6, 26)], fill=shade)
    return img


def make_gear():
    g = Image.new('RGBA', (96, 40), (0, 0, 0, 0))
    d = ImageDraw.Draw(g)
    for x in (30, 52, 82):
        d.rectangle([x, 31, x + 1, 36], fill=rgba('#5a607a'))
        d.rectangle([x - 1, 36, x + 2, 39], fill=rgba('#1b1d26'))
    return g


PLANE = make_plane()
GEAR = make_gear()
# The point on the sprite (wheels, under the nose) that sits on the runway.
WHEEL_DX, WHEEL_DY = 52, 39


def plane_image(pitch, gear_down, t):
    img = PLANE.copy()
    if gear_down:
        img = Image.alpha_composite(img, GEAR)
    big = Image.new('RGBA', (140, 110), (0, 0, 0, 0))
    big.alpha_composite(img, (22, 35))
    lights = Image.new('RGBA', big.size, (0, 0, 0, 0))
    # Navigation lights: red tail, green wing tip; white strobe blinking.
    paste_glow(lights, GLOW_RED, 22 + 10, 35 + 8)
    paste_glow(lights, GLOW_GREEN, 22 + 50, 35 + 34)
    if (t * 1.2) % 1.0 < 0.12:
        paste_glow(lights, GLOW_WHITE, 22 + 12, 35 + 6)
    big = Image.alpha_composite(big, lights)
    if pitch:
        big = big.rotate(pitch, resample=Image.NEAREST, center=(22 + WHEEL_DX, 35 + WHEEL_DY))
    return big, (22 + WHEEL_DX, 35 + WHEEL_DY)


def landing_beam(length, alpha):
    beam = Image.new('RGBA', (length + 20, 40), (0, 0, 0, 0))
    d = ImageDraw.Draw(beam)
    d.polygon([(0, 18), (length, 4), (length, 36), (0, 22)], fill=(255, 236, 190, alpha))
    return beam.filter(ImageFilter.GaussianBlur(4))


BEAM = landing_beam(110, 70)


# ------------------------------------------------------------------ render

def build_layers():
    sky = make_sky()
    moon = make_moon()
    hills = make_hills()
    town, beacons = make_town()
    forest = make_forest()
    ground = make_ground()
    return sky, moon, hills, town, beacons, forest, ground


def frame(t, layers):
    sky, moon, hills, town, beacons, forest, ground = layers
    cam = camera_x(t)
    img = sky.copy()
    draw_stars(img, t, cam * 0.02)
    img.alpha_composite(moon, (MOON_C[0] - moon.width // 2, MOON_C[1] - moon.height // 2))
    hx = int(cam * 0.12)
    img.alpha_composite(hills.crop((hx, 0, hx + W, H)))
    cx = int(cam * 0.35)
    img.alpha_composite(town.crop((cx, 0, cx + W, H)))
    # Red lights on the water tower and the town hall flagpole blink slowly.
    if (t % 2.0) < 1.0:
        for x, y in beacons:
            sx = x - cx
            if -8 <= sx < W + 8:
                paste_glow(img, GLOW_RED, sx, y - 1)
    fx = int(cam * 0.6)
    img.alpha_composite(forest.crop((fx, 0, fx + W, H)))
    gx = int(cam)
    img.alpha_composite(ground.crop((gx, 0, gx + W, H)))
    # Runway edge lights (yellow, as on the map) and green threshold lights.
    for (x, y) in RUNWAY_LIGHTS:
        sx = x - gx
        if -8 < sx < W + 8:
            paste_glow(img, GLOW_SMALL_WARM, sx, y)
    for (x, y) in THRESHOLD_LIGHTS:
        sx = x - gx
        if -8 < sx < W + 8:
            paste_glow(img, GLOW_GREEN if (int(t * 3) + y // 5) % 5 else GLOW_SMALL_WARM, sx, y)
    # Control tower beacon.
    if (t % 1.6) < 0.4:
        paste_glow(img, GLOW_RED, TOWER_BEACON[0] - gx, TOWER_BEACON[1])

    # The plane.
    state = plane_state(t)
    if state is not None:
        x, y, pitch, _ = state
        sprite, (ax, ay) = plane_image(pitch, gear_down=t < 17.6, t=t)
        sx = x - gx
        if pitch == 0 or y > RUNWAY_Y - 20:
            img.alpha_composite(BEAM, (int(sx + 40), int(y - 22)))
        img.alpha_composite(sprite, (int(sx - ax + 0), int(y - ay)))
    else:
        # Climb across the moon and away: screen space, shrinking.
        u = (t - 19) / 8.0                     # 0..1 from 19 s to 27 s
        x19, y19, _, _ = plane_state(18.999)
        start = (x19 - camera_x(18.999), y19)
        # Pass right over the moon at about u = 0.62.
        p0 = np.array(start)
        p1 = np.array([300.0, 120.0])
        p2 = np.array([MOON_C[0] - 2.0, MOON_C[1] + 2.0])
        p3 = np.array([520.0, 10.0])
        uu = min(1.0, u)
        pos = ((1 - uu) ** 3) * p0 + 3 * ((1 - uu) ** 2) * uu * p1 + 3 * (1 - uu) * uu * uu * p2 + (uu ** 3) * p3
        scale = max(0.18, 1.0 - 0.85 * smooth(uu))
        sprite, (ax, ay) = plane_image(11 + 4 * smooth(uu), gear_down=False, t=t)
        if scale < 0.999:
            sw = max(2, int(sprite.width * scale))
            sh = max(2, int(sprite.height * scale))
            sprite = sprite.resize((sw, sh), Image.NEAREST)
            ax, ay = ax * scale, ay * scale
        if u < 1.0:
            # In front of the moon the plane is a dark silhouette.
            dx = pos[0] - MOON_C[0]
            dy = pos[1] - MOON_C[1]
            if dx * dx + dy * dy < (MOON_R + 6) ** 2:
                arr = np.array(sprite)
                solid = arr[:, :, 3] > 0
                arr[solid, :3] = (arr[solid, :3] * 0.18).astype(np.uint8)
                sprite = Image.fromarray(arr, 'RGBA')
            img.alpha_composite(sprite, (int(pos[0] - ax), int(pos[1] - ay)))
        else:
            # Far away: one blinking light.
            if (t * 1.2) % 1.0 < 0.25:
                paste_glow(img, GLOW_WHITE, min(W - 2, pos[0]), max(2, pos[1]))

    # Fade in / out.
    fade = 1.0
    if t < 1.2:
        fade = t / 1.2
    elif t > DURATION - 1.8:
        fade = max(0.0, (DURATION - t) / 1.8)
    out = img.convert('RGB')
    if fade < 1.0:
        out = Image.eval(out, lambda v: int(v * fade))
    return out


# ------------------------------------------------------------------ audio

SR = 48000


def adsr_note(f, dur, vol, decay=1.6):
    n = int(dur * SR)
    t = np.arange(n) / SR
    # Soft electric-piano: a few harmonics, fast attack, long decay.
    w = (np.sin(2 * np.pi * f * t) + 0.35 * np.sin(4 * np.pi * f * t)
         + 0.12 * np.sin(6 * np.pi * f * t))
    env = np.minimum(1, t / 0.008) * np.exp(-t * decay)
    return w * env * vol


def note_f(name):
    idx = {'C': 0, 'D': 2, 'E': 4, 'F': 5, 'G': 7, 'A': 9, 'B': 11, 'Bb': 10}
    n, o = name[:-1], int(name[-1])
    return 440 * 2 ** ((12 * (o + 1) + idx[n] - 69) / 12)


def music_track(n):
    out = np.zeros(n)
    bpm = 76
    beat = 60 / bpm
    chords = [['F3', 'A3', 'C4'], ['D3', 'F3', 'A3'], ['Bb2', 'D3', 'F3'], ['C3', 'E3', 'G3']] * 3
    melody = [
        ('C5', 0, 1.5), ('A4', 1.5, .5), ('C5', 2, 1), ('F5', 3, 1),
        ('E5', 4, 1.5), ('D5', 5.5, .5), ('A4', 6, 2),
        ('Bb4', 8, 1), ('D5', 9, 1), ('F5', 10, 1.5), ('E5', 11.5, .5),
        ('G5', 12, 3), ('-', 15, 1),
        ('A5', 16, 1.5), ('G5', 17.5, .5), ('F5', 18, 1), ('C5', 19, 1),
        ('D5', 20, 1.5), ('E5', 21.5, .5), ('F5', 22, 2),
        ('Bb4', 24, 1), ('D5', 25, 1), ('G5', 26, 1), ('F5', 27, 1),
        ('E5', 28, 2), ('G5', 30, 2),
        ('A5', 32, 1.5), ('C6', 33.5, .5), ('A5', 34, 1), ('F5', 35, 1),
        ('D5', 36, 2), ('F5', 38, 2),
        ('Bb4', 40, 1), ('D5', 41, 1), ('F5', 42, 1), ('A5', 43, 1),
        ('F5', 44, 4),
    ]
    for bar, chord in enumerate(chords):
        for i, name in enumerate(chord):
            s = int((bar * 4 + i * 0.5) * beat * SR)
            note = adsr_note(note_f(name), 4 * beat, 0.05, 0.9)
            out[s:s + len(note)] += note[:max(0, n - s)]
    for name, start, length in melody:
        if name == '-':
            continue
        s = int(start * beat * SR)
        note = adsr_note(note_f(name), length * beat + 0.6, 0.075, 1.2)
        out[s:s + len(note)] += note[:max(0, n - s)]
    return out


def lowpass(x, alpha):
    y = np.empty_like(x)
    acc = 0.0
    for i in range(len(x)):
        acc += alpha * (x[i] - acc)
        y[i] = acc
    return y


def soundtrack():
    n = int(DURATION * SR)
    t = np.arange(n) / SR
    # Night ambience: soft wind and crickets.
    wind = lowpass(rng.uniform(-1, 1, n), 0.01) * 0.6
    crickets = np.zeros(n)
    for start in np.arange(0.3, DURATION, 0.9):
        for k in range(3):
            s = int((start + k * 0.06) * SR)
            m = int(0.035 * SR)
            if s + m < n:
                tt = np.arange(m) / SR
                crickets[s:s + m] += np.sin(2 * np.pi * 4300 * tt) * np.sin(np.pi * tt / tt[-1]) * 0.04
    # Engine: a whine that rises before take-off and a roar during it.
    def env_at(times, values):
        return np.interp(t, times, values)
    whine_f = env_at([0, 9, 11, 16, 19, 27, 32], [900, 1000, 1500, 1900, 2000, 1500, 1300])
    whine_v = env_at([0, 3, 9, 11, 14, 19, 24, 28, 32], [0.0, 0.05, 0.08, 0.14, 0.18, 0.12, 0.04, 0.01, 0.0])
    whine = np.sin(2 * np.pi * np.cumsum(whine_f) / SR) * whine_v
    roar_v = env_at([0, 9, 10.5, 12, 16, 19, 23, 28, 32], [0.02, 0.05, 0.25, 0.55, 0.7, 0.5, 0.18, 0.03, 0.0])
    roar = lowpass(rng.uniform(-1, 1, n), 0.06) * 3.0 * roar_v
    rumble = np.sin(2 * np.pi * 55 * t + np.sin(2 * np.pi * 0.7 * t)) * roar_v * 0.25
    music_v = env_at([0, 2, 10, 16, 20, 32], [0.0, 0.8, 0.6, 0.75, 1.0, 1.0])
    music = music_track(n) * music_v
    fade = np.clip(np.minimum(t / 1.2, (DURATION - t) / 1.8), 0, 1)
    mono_fx = (wind * 0.05 + crickets + whine + roar + rumble) * fade
    music *= fade
    # Pan the engine from left to right as the plane passes.
    pan = env_at([0, 9, 19, 27, 32], [0.25, 0.4, 0.6, 0.85, 0.9])
    left = mono_fx * np.sqrt(1 - pan) + music * 0.9
    right = mono_fx * np.sqrt(pan) + music * 0.9
    stereo = np.stack([left, right], axis=1)
    stereo /= max(1e-6, np.max(np.abs(stereo))) / 0.85
    return (stereo * 32767).astype('<i2')


def write_wav(path, stereo):
    with wave.open(path, 'wb') as w:
        w.setnchannels(2)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(stereo.tobytes())


# ------------------------------------------------------------------ main

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--ffmpeg', required=True)
    parser.add_argument('--preview', help='folder: also save a few frames as PNG')
    args = parser.parse_args()

    layers = build_layers()
    with tempfile.TemporaryDirectory() as tmp:
        audio_path = os.path.join(tmp, 'sound.wav')
        write_wav(audio_path, soundtrack())
        cmd = [args.ffmpeg, '-y', '-loglevel', 'error',
               '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', f'{W * SCALE}x{H * SCALE}',
               '-r', str(FPS), '-i', '-', '-i', audio_path,
               '-c:v', 'libx264', '-profile:v', 'high', '-pix_fmt', 'yuv420p',
               '-preset', 'slow', '-crf', '20', '-tune', 'animation',
               '-c:a', 'aac', '-b:a', '192k', '-ar', str(SR), '-ac', '2',
               '-movflags', '+faststart', '-shortest', OUT]
        proc = subprocess.Popen(cmd, stdin=subprocess.PIPE)
        for i in range(FRAMES):
            t = i / FPS
            img = frame(t, layers)
            if args.preview and i % (FPS * 2) == 0:
                os.makedirs(args.preview, exist_ok=True)
                img.save(os.path.join(args.preview, f'frame_{int(t):02d}s.png'))
            big = img.resize((W * SCALE, H * SCALE), Image.NEAREST)
            proc.stdin.write(big.tobytes())
        proc.stdin.close()
        if proc.wait() != 0:
            raise SystemExit('ffmpeg failed')
    print('wrote', os.path.relpath(OUT, ROOT))


if __name__ == '__main__':
    main()
