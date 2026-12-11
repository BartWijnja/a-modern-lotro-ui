"""Drawing for the game skin (art v5): every piece is drawn from scratch in the
DESIGN.md palette. Used by generate_skin.py; kinds come from its classify().

Look (DESIGN.md §5-6):
- Surfaces are walnut with a faint leather grain (about ±4% lightness).
- Lines are 1 px bronze with a 1 px darker line beside them, so frames read as
  engraved rather than drawn. Gold is kept for what is active, selected or
  primary, and for the small corner ornaments of windows.
- Depth comes from shadows: a soft drop shadow around windows, inner shadows in
  wells and inset boxes, a bevel highlight on buttons.
- Gradients stay within about 8% lightness.
"""

import random

import generate_textures as gt


def hexc(h):
    return (int(h[0:2], 16) / 255, int(h[2:4], 16) / 255, int(h[4:6], 16) / 255)


INK = hexc("15100B")
WALNUT_D = hexc("241C14")
WALNUT = hexc("33281D")
WALNUT_L = hexc("3F3224")
BRONZE = hexc("7A5C34")
BRONZE_D = hexc("4A3824")
OLD_GOLD = hexc("B8913A")
BRIGHT = hexc("E2C06C")
SHADOW = (0.02, 0.015, 0.01)
GREY = (0.12, 0.11, 0.10)
GREY_L = (0.16, 0.15, 0.14)


class Grain:
    """One big tileable leather grain; pieces sample from it."""
    SIZE = 512

    def __init__(self):
        rng = random.Random(42)
        n = self.SIZE
        big = gt.value_noise(n, n, 64, rng)
        mid = gt.value_noise(n, n, 16, rng)
        fine = gt.value_noise(n, n, 4, rng)
        self.v = [[0.45 * big[y][x] + 0.30 * mid[y][x] + 0.25 * fine[y][x] + (rng.random() - 0.5) * 0.08
                   for x in range(n)] for y in range(n)]

    def at(self, x, y):
        return self.v[int(y) % self.SIZE][int(x) % self.SIZE]


def mix(a, b, t):
    return (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t)


def scale(c, f):
    return (min(1.0, c[0] * f), min(1.0, c[1] * f), min(1.0, c[2] * f))


def over(img, x, y, rgb, a):
    """Alpha-composite rgb/a over the pixel at x, y."""
    if a <= 0 or not (0 <= x < img.w and 0 <= y < img.h):
        return
    p = img.px[y * img.w + x]
    out_a = a + p[3] * (1 - a)
    if out_a <= 0:
        return
    r = [(rgb[i] * a + p[i] * p[3] * (1 - a)) / out_a for i in range(3)]
    img.px[y * img.w + x] = (r[0], r[1], r[2], out_a)


def hline(img, y, rgb, a, x0=0, x1=None):
    for x in range(x0, img.w if x1 is None else x1):
        over(img, x, y, rgb, a)


def vline(img, x, rgb, a, y0=0, y1=None):
    for y in range(y0, img.h if y1 is None else y1):
        over(img, x, y, rgb, a)


def surface(grain, w, h, base=WALNUT_D, alpha=0.96, ox=0, oy=0, top=1.0, bottom=1.0, amount=0.09):
    """Grained surface; top/bottom are lightness factors for a subtle vertical shade."""
    img = gt.Image(w, h)
    for y in range(h):
        shade = top + (bottom - top) * (y / max(1, h - 1))
        for x in range(w):
            f = shade * (1 + amount * (grain.at(x + ox, y + oy) - 0.5))
            c = scale(base, f)
            img.px[y * w + x] = (c[0], c[1], c[2], alpha)
    return img


def sides_set(side):
    """'tl' -> {'t','l'}; None -> all four."""
    return set("tblr") if side is None else set(side)


def dist(x, y, w, h, sides):
    """Distance in px to the nearest of the given outer sides (big if none)."""
    d = 999
    if "t" in sides: d = min(d, y)
    if "b" in sides: d = min(d, h - 1 - y)
    if "l" in sides: d = min(d, x)
    if "r" in sides: d = min(d, w - 1 - x)
    return d


def diamond(img, cx, cy, r, rgb, a=1.0, core=None):
    for y in range(cy - r, cy + r + 1):
        for x in range(cx - r, cx + r + 1):
            if abs(x - cx) + abs(y - cy) <= r:
                over(img, x, y, rgb, a)
    if core:
        over(img, cx, cy, core, a)


# --- windows ------------------------------------------------------------------

SHADOW_W = 4   # soft drop shadow inside the window's outer 4 px
BORDER_AT = SHADOW_W


def window_edge(grain, w, h, side, ox=0, oy=0):
    s = sides_set(side)
    img = surface(grain, w, h, ox=ox, oy=oy)
    for y in range(h):
        for x in range(w):
            d = dist(x, y, w, h, s)
            if d < SHADOW_W:
                a = 0.10 + 0.12 * d
                img.px[y * w + x] = (SHADOW[0], SHADOW[1], SHADOW[2], a)
            elif d == BORDER_AT:
                img.px[y * w + x] = (INK[0], INK[1], INK[2], 1.0)
            elif d == BORDER_AT + 1:
                img.px[y * w + x] = (BRONZE[0], BRONZE[1], BRONZE[2], 1.0)
            elif d == BORDER_AT + 2:
                over(img, x, y, INK, 0.85)
            elif d == BORDER_AT + 3:
                over(img, x, y, WALNUT_L, 0.55)   # bevel: a lit inner edge
            elif d == BORDER_AT + 4:
                over(img, x, y, WALNUT_L, 0.25)
            elif d < 36:
                # A soft vignette towards the frame, so the panel has depth.
                over(img, x, y, SHADOW, 0.16 * (1 - (d - BORDER_AT - 5) / (31 - BORDER_AT)) ** 2)
    if len(s) == 2 and w >= 24 and h >= 24:
        corner_ornament(img, s)
    return img


def corner_ornament(img, s):
    """A small gold bracket with a diamond knot, inside the window corner."""
    w, h = img.w, img.h
    inset, arm = BORDER_AT + 6, 12
    cx = inset if "l" in s else w - 1 - inset
    cy = inset if "t" in s else h - 1 - inset
    dx = 1 if "l" in s else -1
    dy = 1 if "t" in s else -1
    for i in range(arm):
        fade = 1.0 - i / arm * 0.7
        over(img, cx + dx * i, cy, OLD_GOLD, fade)
        over(img, cx, cy + dy * i, OLD_GOLD, fade)
        over(img, cx + dx * i, cy + dy, INK, 0.5 * fade)
        over(img, cx + dx, cy + dy * i, INK, 0.5 * fade)
    diamond(img, cx - dx * 3, cy - dy * 3, 2, OLD_GOLD, 1.0, core=BRIGHT)


def plaque(grain, w, h, part, ox=0, oy=0):
    """The window title tab. Its band sits at rows 13-36 of the 42 px piece
    (measured from the official piece's shape); caps end in a diamond knot."""
    img = gt.Image(w, h)
    top, bot = 13, min(h - 6, 36)
    x0 = 9 if part == "l" else 0
    x1 = w - 9 if part == "r" else w
    for y in range(top, bot + 1):
        shade = 1.06 - 0.10 * (y - top) / max(1, bot - top)
        for x in range(x0, x1):
            f = shade * (1 + 0.08 * (grain.at(x + ox, y + oy) - 0.5))
            c = scale(WALNUT, f)
            img.px[y * w + x] = (c[0], c[1], c[2], 0.97)
    hline(img, top, OLD_GOLD, 1.0, x0, x1)
    hline(img, top + 1, INK, 0.7, x0, x1)
    hline(img, bot, BRONZE, 1.0, x0, x1)
    hline(img, bot - 1, INK, 0.5, x0, x1)
    for i, a in enumerate((0.40, 0.25, 0.12, 0.05)):
        if bot + 1 + i < h:
            hline(img, bot + 1 + i, SHADOW, a, x0, x1)
    if part in ("l", "r"):
        edge = x0 if part == "l" else x1 - 1
        vline(img, edge, BRONZE, 1.0, top, bot + 1)
        vline(img, edge + (1 if part == "l" else -1), INK, 0.6, top + 1, bot)
        cx = 4 if part == "l" else w - 5
        cy = (top + bot) // 2
        diamond(img, cx, cy, 3, OLD_GOLD, 1.0, core=BRIGHT)
        hline(img, cy, OLD_GOLD, 0.8, min(cx, edge), max(cx, edge) + 1)
    return img


def header(grain, w, h, ox=0, oy=0):
    """Section headers and other title strips: walnut with a thin double rule."""
    img = surface(grain, w, h, base=WALNUT, alpha=0.96, ox=ox, oy=oy, top=1.05, bottom=0.97)
    if h >= 6:
        hline(img, h - 3, OLD_GOLD, 0.9)
        hline(img, h - 2, INK, 0.6)
        hline(img, h - 1, BRONZE, 1.0)
    else:
        hline(img, h - 1, BRONZE, 1.0)
    return img


# --- boxes inside windows -------------------------------------------------------

def inset_edge(w, h, side):
    """Inner boxes (lists, fields, trait boxes): a dark well with a dim bronze
    line and an inner shadow. No gold inside windows."""
    s = sides_set(side)
    img = gt.Image(w, h)
    for y in range(h):
        for x in range(w):
            d = dist(x, y, w, h, s)
            if d == 0:
                img.px[y * w + x] = (BRONZE_D[0], BRONZE_D[1], BRONZE_D[2], 1.0)
            else:
                a = 0.45 + (0.30 * max(0.0, 1 - (d - 1) / 5) if d < 999 else 0)
                img.px[y * w + x] = (INK[0], INK[1], INK[2], min(0.85, a))
    return img


def inner_shadow(w, h, side):
    s = sides_set(side)
    span = max(1, min(w, h) if len(s) == 1 else max(w, h))
    img = gt.Image(w, h)
    for y in range(h):
        for x in range(w):
            d = dist(x, y, w, h, s)
            t = max(0.0, 1 - d / span)
            img.px[y * w + x] = (SHADOW[0], SHADOW[1], SHADOW[2], 0.55 * t * t)
    return img


def solid(w, h, rgb, a):
    img = gt.Image(w, h)
    img.px = [(rgb[0], rgb[1], rgb[2], a)] * (w * h)
    return img


def row(w, h, state, side):
    """List rows: calm. A faint separator, a gold tint when hovered/selected."""
    s = sides_set(side) if side else set()
    img = gt.Image(w, h)
    if state in ("light", "down", "active", "primary"):
        a = 0.18 if state != "light" else 0.10
        img.px = [(OLD_GOLD[0], OLD_GOLD[1], OLD_GOLD[2], a)] * (w * h)
        if "t" in s: hline(img, 0, OLD_GOLD, 0.7)
        if "b" in s: hline(img, h - 1, OLD_GOLD, 0.7)
    else:
        img.px = [(INK[0], INK[1], INK[2], 0.25)] * (w * h)
        if "b" in s: hline(img, h - 1, BRONZE_D, 0.8)
    return img


# --- controls ------------------------------------------------------------------

def button(w, h, state, side, primary=False):
    # Buttons are 3-slice (left, mid, right): every piece has top and bottom lines.
    s = set("tb") | (set(side) & set("lr") if side else (set() if side == "" else set("lr")))
    if state == "ghost":
        top, bot, line, lit = GREY_L, GREY, (0.28, 0.26, 0.23), None
    elif state == "down":
        top, bot, line, lit = WALNUT_D, WALNUT, OLD_GOLD if primary else BRONZE, None
    elif state == "light":
        top, bot, line, lit = scale(WALNUT_L, 1.18), scale(WALNUT, 1.12), BRIGHT if primary else OLD_GOLD, 0.9
    else:
        top, bot, line, lit = WALNUT_L, WALNUT, OLD_GOLD if primary else BRONZE, 0.7
    img = gt.Image(w, h)
    for y in range(h):
        c = mix(top, bot, y / max(1, h - 1))
        for x in range(w):
            img.px[y * w + x] = (c[0], c[1], c[2], 0.97 if state != "ghost" else 0.85)
    if lit and h >= 6:
        hline(img, 1, scale(top, 1.35), lit * 0.6)
        hline(img, h - 2, INK, 0.5)
    if state == "down" and h >= 6:
        hline(img, 1, INK, 0.7)
        hline(img, 2, INK, 0.3)
    if "t" in s: hline(img, 0, line, 1.0)
    if "b" in s: hline(img, h - 1, line, 1.0)
    if "l" in s: vline(img, 0, line, 1.0)
    if "r" in s: vline(img, w - 1, line, 1.0)
    return img


def tab(grain, w, h, state, side, ox=0, oy=0):
    """Inactive tabs sit back (darker, dim line); the active tab merges into
    the panel below with a gold line on top."""
    s = sides_set(side) if side else set("lr")
    if state == "active":
        img = surface(grain, w, h, base=WALNUT_D, ox=ox, oy=oy, top=1.06, bottom=1.0)
        for d, c, a in ((0, OLD_GOLD, 1.0), (1, BRIGHT, 0.35)):
            hline(img, d, c, a)
        edge = BRONZE
    else:
        base = scale(WALNUT_D, 0.62) if state != "light" else WALNUT
        img = surface(grain, w, h, base=base, ox=ox, oy=oy, top=1.0, bottom=0.94)
        hline(img, 0, BRONZE if state == "light" else BRONZE_D, 1.0)
        hline(img, h - 1, BRONZE, 1.0)
        edge = BRONZE if state == "light" else BRONZE_D
        if state == "ghost":
            for i, p in enumerate(img.px):
                g = (p[0] + p[1] + p[2]) / 3
                img.px[i] = (g, g, g, p[3] * 0.8)
    if "l" in s: vline(img, 0, edge, 1.0)
    if "r" in s: vline(img, w - 1, edge, 1.0)
    return img


def strip(grain, w, h, ox=0, oy=0):
    """Button bars and strips."""
    img = surface(grain, w, h, base=WALNUT, ox=ox, oy=oy, top=1.04, bottom=0.96)
    hline(img, 0, scale(WALNUT_L, 1.2), 0.6)
    hline(img, h - 1, BRONZE, 1.0)
    return img


def selection(w, h, state):
    if state in ("down", "active"):
        img = solid(w, h, OLD_GOLD, 0.20)
        hline(img, 0, OLD_GOLD, 0.8)
        hline(img, h - 1, OLD_GOLD, 0.8)
        return img
    if state == "light":
        img = solid(w, h, BRIGHT, 0.10)
        hline(img, 0, OLD_GOLD, 0.35)
        hline(img, h - 1, OLD_GOLD, 0.35)
        return img
    return solid(w, h, INK, 0.0 if state == "ghost" else 0.18)


def track(w, h):
    img = solid(w, h, INK, 0.80)
    if w <= h:
        vline(img, 0, BRONZE_D, 1.0)
        vline(img, w - 1, BRONZE_D, 1.0)
    else:
        hline(img, 0, BRONZE_D, 1.0)
        hline(img, h - 1, BRONZE_D, 1.0)
    return img


def thumb(w, h, light, ends):
    img = gt.Image(w, h)
    vertical = h >= w
    for y in range(h):
        for x in range(w):
            t = x / max(1, w - 1) if vertical else y / max(1, h - 1)
            c = mix(scale(WALNUT_L, 1.25), WALNUT, t)
            img.px[y * w + x] = (c[0], c[1], c[2], 1.0)
    line = OLD_GOLD if light else BRONZE
    if vertical:
        vline(img, 0, line, 1.0)
        vline(img, w - 1, line, 1.0)
        if "t" in ends: hline(img, 0, line, 1.0)
        if "b" in ends: hline(img, h - 1, line, 1.0)
    else:
        hline(img, 0, line, 1.0)
        hline(img, h - 1, line, 1.0)
        if "l" in ends: vline(img, 0, line, 1.0)
        if "r" in ends: vline(img, w - 1, line, 1.0)
    return img


def divider(w, h):
    """An engraved bronze rule with faded ends and a small gold knot in the middle."""
    img = gt.Image(w, h)
    horizontal = w >= h
    length = w if horizontal else h
    mid = (h if horizontal else w) // 2
    for i in range(length):
        fade = min(1.0, min(i, length - 1 - i) / max(1, length * 0.15))
        if horizontal:
            over(img, i, mid, BRONZE, fade)
            over(img, i, mid + 1, INK, 0.7 * fade)
        else:
            over(img, mid, i, BRONZE, fade)
            over(img, mid + 1, i, INK, 0.7 * fade)
    if length >= 48 and min(w, h) >= 5:
        c = length // 2
        if horizontal:
            diamond(img, c, mid, 2, OLD_GOLD, 1.0, core=BRIGHT)
        else:
            diamond(img, mid, c, 2, OLD_GOLD, 1.0, core=BRIGHT)
    return img


def slot(w, h, side=None, cell=None):
    """Quickslot wells: dark, an inner shadow at the top and left, a dim bronze
    line and a faint highlight at the bottom, so empty slots read as sockets."""
    img = gt.Image(w, h)
    cw = cell or w
    for y in range(h):
        for x in range(w):
            lx = x % cw
            d_top, d_left = y, lx
            a = 0.82
            shade = max(0.0, 1 - min(d_top, d_left) / 4) * 0.12
            img.px[y * w + x] = (INK[0] * (1 - shade), INK[1] * (1 - shade), INK[2] * (1 - shade), a)
    for x0 in range(0, w, cw):
        x1 = min(w, x0 + cw)
        hline(img, 0, BRONZE_D, 1.0, x0, x1)
        hline(img, h - 1, BRONZE_D, 1.0, x0, x1)
        hline(img, h - 2, WALNUT_L, 0.5, x0 + 1, x1 - 1)
        vline(img, x0, BRONZE_D, 1.0)
        vline(img, x1 - 1, BRONZE_D, 1.0)
    return img


def grid(w, h, pitch, cell, off, cols, rows):
    """Bag slot grid: subtle wells (darker surface, a faint rim, an inner shadow)."""
    img = gt.Image(w, h)
    for gy in range(off, off + rows * pitch, pitch):
        for gx in range(off, off + cols * pitch, pitch):
            for y in range(cell):
                for x in range(cell):
                    shade = max(0.0, 1 - min(x, y) / 5) * 0.35
                    img.px[(gy + y) * w + gx + x] = (INK[0] * 0.8, INK[1] * 0.8, INK[2] * 0.8, 0.62 + shade * 0.3)
            for i in range(cell):
                over(img, gx + i, gy, BRONZE_D, 0.55)
                over(img, gx, gy + i, BRONZE_D, 0.55)
                over(img, gx + i, gy + cell - 1, WALNUT_L, 0.45)
                over(img, gx + cell - 1, gy + i, WALNUT_L, 0.45)
    return img


def top_light(w, h):
    """The game's window overlay layer: a warm light from the top, fading out."""
    img = gt.Image(w, h)
    for y in range(h):
        a = 0.10 * max(0.0, 1 - y / (h * 0.55)) ** 2
        for x in range(w):
            edge = min(1.0, min(x, w - 1 - x) / (w * 0.2))
            img.px[y * w + x] = (WALNUT_L[0] * 1.4, WALNUT_L[1] * 1.4, WALNUT_L[2] * 1.4, a * edge)
    return img


def glyph(w, h, which, state):
    """Our own small symbols for chrome buttons that were blue pictures:
    'close' (a cross) and 'menu' (three bars on a square button)."""
    color = {"light": BRIGHT, "down": BRONZE, "ghost": GREY_L}.get(state, OLD_GOLD)
    if which == "close":
        img = gt.Image(w, h)
        m = max(3, w // 4)
        for i in range(m, w - m):
            for dx, rgb, a in ((1, INK, 0.8), (0, color, 1.0)):
                for x, y in ((i + dx, i + dx), (w - 1 - i + dx, i + dx)):
                    over(img, x, y, rgb, a)
                    over(img, x + 1, y, rgb, a * 0.7)
        return img
    size = min(w, h) - 2
    img = gt.Image(w, h)
    btn = button(size, size, state, None)
    x0, y0 = (w - size) // 2, (h - size) // 2
    for y in range(size):
        for x in range(size):
            p = btn.px[y * size + x]
            img.px[(y0 + y) * w + x0 + x] = p
    bar_w = size // 2
    for k in (-1, 0, 1):
        y = y0 + size // 2 + k * max(3, size // 6)
        hline(img, y, color, 1.0, x0 + (size - bar_w) // 2, x0 + (size + bar_w) // 2)
        hline(img, y + 1, INK, 0.6, x0 + (size - bar_w) // 2, x0 + (size + bar_w) // 2)
    return img


def toolbar_band(grain, w, h):
    """The game's bottom toolbar (1024 x 90, stretched across the screen): its
    slot band sits at rows 35-75 and the XP meter below (measured from the
    official piece's shape). A walnut band with an engraved bronze top line."""
    img = gt.Image(w, h)
    band_top, meter_top = 35, 76
    for y in range(h):
        if y < band_top - 6:
            continue
        for x in range(w):
            if y < band_top - 1:
                a = 0.05 * (y - (band_top - 7))
                img.px[y * w + x] = (SHADOW[0], SHADOW[1], SHADOW[2], a)
            elif y < meter_top:
                shade = 1.04 - 0.08 * (y - band_top) / (meter_top - band_top)
                f = shade * (1 + 0.08 * (grain.at(x, y) - 0.5))
                c = scale(WALNUT_D, f)
                img.px[y * w + x] = (c[0], c[1], c[2], 0.90)
            else:
                img.px[y * w + x] = (INK[0], INK[1], INK[2], 0.95)
    hline(img, band_top - 1, INK, 0.8)
    hline(img, band_top, BRONZE, 1.0)
    hline(img, band_top + 1, INK, 0.6)
    hline(img, meter_top - 1, BRONZE_D, 1.0)
    return img


def draw(kind, w, h, grain):
    k = kind[0]
    ox, oy = w * 7, h * 3
    if k == "clear":
        return gt.Image(w, h)
    if k == "toolbar":
        return toolbar_band(grain, w, h) if w >= 256 else solid(w, h, INK, 0.95)
    if k == "panel":
        return surface(grain, w, h, ox=ox, oy=oy)
    if k == "window_edge":
        return window_edge(grain, w, h, kind[1], ox, oy)
    if k == "edge":
        return inset_edge(w, h, kind[1])
    if k == "shadow_edge":
        return inner_shadow(w, h, kind[1])
    if k == "line":
        return solid(w, h, BRONZE_D, 1.0)
    if k == "inset_fill":
        return solid(w, h, INK, 0.70)
    if k == "plaque":
        return plaque(grain, w, h, kind[1], ox, oy)
    if k == "titlebar":
        return header(grain, w, h, ox, oy)
    if k == "row":
        return row(w, h, kind[1], kind[2])
    if k == "button":
        return button(w, h, kind[1], kind[2], primary=len(kind) > 3 and kind[3])
    if k == "tab":
        return tab(grain, w, h, kind[1], kind[2], ox, oy)
    if k == "bar":
        return strip(grain, w, h, ox, oy)
    if k == "selection":
        return selection(w, h, kind[1])
    if k == "track":
        return track(w, h)
    if k == "thumb":
        return thumb(w, h, kind[1], kind[2])
    if k == "divider":
        return divider(w, h)
    if k == "slot":
        return slot(w, h, cell=kind[1])
    if k == "grid":
        return grid(w, h, *kind[1:])
    if k == "top_light":
        return top_light(w, h)
    if k == "glyph":
        return glyph(w, h, kind[1], kind[2])
    raise ValueError(k)
