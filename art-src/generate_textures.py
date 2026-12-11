"""Generates the plugin's textures (original, procedural art).

Run from the repository root:   python art-src/generate_textures.py
Writes .tga files to Plugins/BartWijnja/AModernLotroUI/Resources/ and a
preview image to art-src/preview.png. Standard library only.

All textures are colourless overlays (white or black with alpha): light,
shade and grain. The colours themselves come from the plugin's Theme table,
so players can still recolour everything. Each texture is uniform along the
direction it gets stretched or clipped, so it looks the same whether the
game stretches backgrounds or draws them at native size.
"""

import math
import os
import random
import struct
import zlib

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "Plugins", "BartWijnja", "AModernLotroUI", "Resources")

SHADOW = 6           # px of soft shadow around frames (Theme.SHADOW)
TRIM = 2             # px of gold trim (Theme.TRIM)
LONG = 512           # length of edge/bar textures
GLOSS_HEIGHTS = (10, 12, 14, 16, 20, 28)  # inner heights of bars and pips that get gloss

WHITE = (1.0, 1.0, 1.0)
BLACK = (0.0, 0.0, 0.0)
WARM = (1.0, 0.92, 0.76)


class Image:
    def __init__(self, w, h):
        self.w, self.h = w, h
        self.px = [(0.0, 0.0, 0.0, 0.0)] * (w * h)

    def set(self, x, y, rgb, a):
        self.px[y * self.w + x] = (rgb[0], rgb[1], rgb[2], max(0.0, min(1.0, a)))

    def get(self, x, y):
        return self.px[y * self.w + x]


def to_byte(v):
    return max(0, min(255, int(round(v * 255))))


def write_tga(img, name, folder=None):
    """Uncompressed 32-bit TGA, bottom-left origin (the most widely supported form)."""
    header = struct.pack("<BBBHHBHHHHBB", 0, 0, 2, 0, 0, 0, 0, 0, img.w, img.h, 32, 8)
    rows = []
    for y in range(img.h - 1, -1, -1):
        row = bytearray()
        for x in range(img.w):
            r, g, b, a = img.get(x, y)
            row += bytes((to_byte(b), to_byte(g), to_byte(r), to_byte(a)))
        rows.append(bytes(row))
    with open(os.path.join(folder or OUT, name + ".tga"), "wb") as f:
        f.write(header + b"".join(rows))


def write_png(img, path):
    raw = bytearray()
    for y in range(img.h):
        raw.append(0)
        for x in range(img.w):
            r, g, b, _ = img.get(x, y)
            raw += bytes((to_byte(r), to_byte(g), to_byte(b)))

    def chunk(kind, data):
        c = kind + data
        return struct.pack(">I", len(data)) + c + struct.pack(">I", zlib.crc32(c) & 0xFFFFFFFF)

    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", img.w, img.h, 8, 2, 0, 0, 0))
    png += chunk(b"IDAT", zlib.compress(bytes(raw), 9)) + chunk(b"IEND", b"")
    with open(path, "wb") as f:
        f.write(png)


# --- noise ---------------------------------------------------------------

def value_noise(w, h, cell, rng):
    """Tileable smooth value noise in 0..1."""
    gw, gh = max(1, w // cell), max(1, h // cell)
    grid = [[rng.random() for _ in range(gw)] for _ in range(gh)]

    def smooth(t):
        return t * t * (3 - 2 * t)

    out = []
    for y in range(h):
        gy, fy = divmod(y / cell, 1)
        y0, y1 = int(gy) % gh, (int(gy) + 1) % gh
        row = []
        for x in range(w):
            gx, fx = divmod(x / cell, 1)
            x0, x1 = int(gx) % gw, (int(gx) + 1) % gw
            sx, sy = smooth(fx), smooth(fy)
            top = grid[y0][x0] * (1 - sx) + grid[y0][x1] * sx
            bot = grid[y1][x0] * (1 - sx) + grid[y1][x1] * sx
            row.append(top * (1 - sy) + bot * sy)
        out.append(row)
    return out


# --- textures ------------------------------------------------------------

def panel_grain():
    """Parchment-like mottling for frame backgrounds: warm light and dark blotches."""
    w, h = 512, 256
    rng = random.Random(7)
    big, mid, small = value_noise(w, h, 64, rng), value_noise(w, h, 16, rng), value_noise(w, h, 4, rng)
    img = Image(w, h)
    for y in range(h):
        for x in range(w):
            n = 0.55 * big[y][x] + 0.30 * mid[y][x] + 0.15 * small[y][x]
            n += (rng.random() - 0.5) * 0.06  # fine fibre
            if n > 0.5:
                img.set(x, y, WARM, (n - 0.5) * 0.18)
            else:
                img.set(x, y, BLACK, (0.5 - n) * 0.32)
    return img


def gloss(h):
    """Vertical light falloff for bar fills and pips: bright top edge, soft sheen, darker base."""
    img = Image(LONG, h)
    for y in range(h):
        t = y / (h - 1)
        if y == 0:
            rgb, a = WHITE, 0.38
        elif t < 0.45:
            rgb, a = WHITE, 0.24 * (1 - t / 0.45)
        else:
            rgb, a = BLACK, 0.34 * ((t - 0.45) / 0.55) ** 1.2
        if y == h - 1:
            rgb, a = BLACK, 0.45
        for x in range(LONG):
            img.set(x, y, rgb, a)
    return img


def trim(side):
    """Bevel for the 2 px gold trim: lit from the top-left."""
    rows = {
        # outer pixel first
        "top": [(WHITE, 0.45), (WHITE, 0.15)],
        "left": [(WHITE, 0.35), (WHITE, 0.10)],
        "bottom": [(BLACK, 0.50), (BLACK, 0.20)],
        "right": [(BLACK, 0.45), (BLACK, 0.18)],
    }[side]
    horizontal = side in ("top", "bottom")
    img = Image(LONG, TRIM) if horizontal else Image(TRIM, 256)
    for i in range(TRIM):
        # index along the thickness, counted from the outside edge
        pos = i if side in ("top", "left") else TRIM - 1 - i
        rgb, a = rows[i]
        if horizontal:
            for x in range(img.w):
                img.set(x, pos, rgb, a)
        else:
            for y in range(img.h):
                img.set(pos, y, rgb, a)
    return img


def shadow_alpha(d):
    """d = distance from the frame edge in px (0 = touching the frame)."""
    return 0.55 * max(0.0, 1 - (d + 0.5) / SHADOW) ** 2


def shadow_edge(side):
    horizontal = side in ("top", "bottom")
    img = Image(LONG, SHADOW) if horizontal else Image(SHADOW, 256)
    for i in range(SHADOW):
        d = SHADOW - 1 - i if side in ("top", "left") else i
        a = shadow_alpha(d)
        if horizontal:
            for x in range(img.w):
                img.set(x, i, BLACK, a)
        else:
            for y in range(img.h):
                img.set(i, y, BLACK, a)
    return img


def shadow_corner(corner):
    img = Image(SHADOW, SHADOW)
    for y in range(SHADOW):
        for x in range(SHADOW):
            dx = SHADOW - 1 - x if "l" in corner else x
            dy = SHADOW - 1 - y if "t" in corner else y
            img.set(x, y, BLACK, shadow_alpha(math.hypot(dx, dy)))
    return img


# --- preview ------------------------------------------------------------

def blend(base, overlay):
    r, g, b, a = overlay
    return tuple(base[i] * (1 - a) + (r, g, b)[i] * a for i in range(3)) + (1.0,)


def paint(canvas, x0, y0, w, h, color=None, tex=None):
    for y in range(h):
        for x in range(w):
            cx, cy = x0 + x, y0 + y
            if 0 <= cx < canvas.w and 0 <= cy < canvas.h:
                p = canvas.get(cx, cy)
                if color is not None:
                    p = blend(p, color)
                if tex is not None:
                    p = blend(p, tex.get(x % tex.w, y % tex.h))
                canvas.px[cy * canvas.w + cx] = p


def preview(t):
    """Composes a player frame roughly the way the plugin layers controls."""
    canvas = Image(300, 200)
    rng = random.Random(3)
    ground = value_noise(300, 200, 20, rng)
    for y in range(200):
        for x in range(300):
            v = 0.38 + 0.25 * ground[y][x]
            canvas.px[y * 300 + x] = (v, v * 0.97, v * 0.92, 1.0)

    def frame(fx, fy, fw, fh, bars):
        S = SHADOW
        paint(canvas, fx - S, fy - S, S, S, tex=t["shadow_tl"])
        paint(canvas, fx + fw, fy - S, S, S, tex=t["shadow_tr"])
        paint(canvas, fx - S, fy + fh, S, S, tex=t["shadow_bl"])
        paint(canvas, fx + fw, fy + fh, S, S, tex=t["shadow_br"])
        paint(canvas, fx, fy - S, fw, S, tex=t["shadow_top"])
        paint(canvas, fx, fy + fh, fw, S, tex=t["shadow_bottom"])
        paint(canvas, fx - S, fy, S, fh, tex=t["shadow_left"])
        paint(canvas, fx + fw, fy, S, fh, tex=t["shadow_right"])
        gold = (0.66, 0.53, 0.30, 1)
        paint(canvas, fx, fy, fw, TRIM, gold, t["trim_top"])
        paint(canvas, fx, fy + fh - TRIM, fw, TRIM, gold, t["trim_bottom"])
        paint(canvas, fx, fy + TRIM, TRIM, fh - 2 * TRIM, gold, t["trim_left"])
        paint(canvas, fx + fw - TRIM, fy + TRIM, TRIM, fh - 2 * TRIM, gold, t["trim_right"])
        paint(canvas, fx + TRIM, fy + TRIM, fw - 2 * TRIM, fh - 2 * TRIM, (0.10, 0.075, 0.05, 0.94), t["panel_grain"])
        for (bx, by, bw, bh, color, frac) in bars:
            paint(canvas, fx + bx, fy + by, bw, bh, (0.03, 0.02, 0.015, 1))
            paint(canvas, fx + bx + 1, fy + by + 1, bw - 2, bh - 2, (0.05, 0.035, 0.025, 0.95))
            fill = int((bw - 2) * frac)
            paint(canvas, fx + bx + 1, fy + by + 1, fill, bh - 2, color, t["gloss_%d" % (bh - 2)])

    frame(30, 30, 240, 76, [(6, 28, 228, 22, (0.62, 0.09, 0.08, 1), 0.8),
                            (6, 54, 228, 16, (0.16, 0.36, 0.76, 1), 0.55)])
    pips = [(6 + i * 20, 6, 16, 16, (0.86, 0.42, 0.12, 1), 1.0 if i < 3 else 0.0) for i in range(5)]
    frame(30, 114, 240, 28, pips)
    write_png(canvas, os.path.join(ROOT, "art-src", "preview.png"))


def icon():
    """32x32 plugin icon for the plugin manager: dark panel, gold trim, gold diamond."""
    size = 32
    img = Image(size, size)
    for y in range(size):
        for x in range(size):
            edge = min(x, y, size - 1 - x, size - 1 - y)
            if edge < 2:
                c = (0.86, 0.72, 0.42) if edge == 0 else (0.66, 0.53, 0.30)
            else:
                c = (0.10, 0.075, 0.05)
            # Diamond: |dx| + |dy| <= 9, with a lighter upper-left half.
            d = abs(x - 15.5) + abs(y - 15.5)
            if d <= 9:
                c = (0.92, 0.78, 0.45) if (x + y) < 31 else (0.62, 0.48, 0.24)
            img.set(x, y, c, 1.0)
    return img


def main():
    os.makedirs(OUT, exist_ok=True)
    t = {"panel_grain": panel_grain(), "icon": icon()}
    for h in GLOSS_HEIGHTS:
        t["gloss_%d" % h] = gloss(h)
    for side in ("top", "bottom", "left", "right"):
        t["trim_" + side] = trim(side)
        t["shadow_" + side] = shadow_edge(side)
    for corner in ("tl", "tr", "bl", "br"):
        t["shadow_" + corner] = shadow_corner(corner)
    for name, img in sorted(t.items()):
        write_tga(img, name)
    preview(t)
    print("wrote %d textures to %s and art-src/preview.png" % (len(t), OUT))


if __name__ == "__main__":
    main()
