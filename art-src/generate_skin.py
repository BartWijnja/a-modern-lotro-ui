"""Generates the complete AModernLotroUI game skin: ui/skins/AModernLotroUI/.

Run from the repository root:   python art-src/generate_skin.py

Input: art-src/skin_assets.tsv, the ArtAssetIDs with their current sizes from
the community-maintained Unofficial Update 50.2 Skinning Pack. Sizes matter:
several pieces changed size since the official 7.2 pack (text buttons went from
147/120 px wide to 20/1 px), and old-size images left them blue in-game.
Only names, sizes and shape statistics are used:
every image is drawn from scratch in the plugin's gold/brown style, nothing
from the pack's art is copied or modified (its license forbids distributing
it).

Each ID is classified by the words in its name (see classify): window
backgrounds, edges and corners, title bars, tabs, text buttons, selection
highlights, scroll bars, dividers and the bottom toolbar get a new look.
Icons, portraits, class/store/map art and character creation are left alone,
so every button keeps its recognisable picture.
"""

import os
import random
import re
import sys

import generate_textures as gt

ROOT = gt.ROOT
SKIN = os.path.join(ROOT, "ui", "skins", "AModernLotroUI")
ASSETS = os.path.join(ROOT, "art-src", "skin_assets.tsv")

BROWN = (0.10, 0.075, 0.05)
BROWN_LIGHT = (0.20, 0.15, 0.10)
GOLD = (0.66, 0.53, 0.30)
GOLD_LIGHT = (0.86, 0.72, 0.42)
GOLD_DARK = (0.36, 0.27, 0.14)
GREY = (0.35, 0.33, 0.30)
TRIM = 2

# Words that mark art to leave alone (meaningful pictures, not window chrome).
SKIP = {
    "icon", "icons", "pip", "pips", "star", "stars", "chargen", "mtx", "store", "buynow", "portrait",
    "race", "crest", "logo", "seal", "triskel", "gem", "hope", "dread", "radar", "cursor", "emote",
    "map", "minimap", "compass", "class", "classtraits", "rank", "coin", "flag", "symbol", "glyph",
    "rune", "fervor", "atunement", "attunement", "gambit", "mount", "horse", "pet", "avatar",
    "checkbox", "check", "radio", "arrow", "arrows", "plus", "minus", "close", "x", "lock", "lockbox",
    "deed", "loading", "splash", "screen", "creature", "relic", "relicforge", "itemadvancement",
}
FRAMEISH = {
    "box", "border", "frame", "panel", "basepanel", "silver", "adorn", "noadorn", "innershadow",
    "tooltip", "window", "edge", "corner", "basebox", "backdrop", "elements", "coloredboxes",
}
BACKGROUND = {"background", "backgrounds", "bg", "backdrop", "center", "centre", "fill", "base"}
LIGHT_STATES = {"rollover", "mouseover", "highlight", "highlighted", "hover", "over"}
DOWN_STATES = {"pressed", "down", "selected"}
GHOST_STATES = {"ghosted", "ghost", "disabled", "inactive"}
ACTIVE_STATES = {"active", "front", "on"}


def tokens(name):
    parts = re.split(r"[_\-\s.]+|(?<=[a-z])(?=[A-Z])", name)
    return {p.lower() for p in parts if p and not p.isdigit()}


def side_of(t):
    """Which side(s) of a frame a piece sits on: 'tl','t','tr','l','r','bl','b','br' or None."""
    top = bool(t & {"top", "upper", "tc", "topmid", "tl", "tr"})
    bottom = bool(t & {"bottom", "lower", "bc", "bottommid", "bl", "br"})
    left = bool(t & {"left", "l", "ml", "tl", "bl", "midleft"})
    right = bool(t & {"right", "r", "mr", "tr", "br", "midright"})
    v = "t" if top and not bottom else ("b" if bottom and not top else "")
    h = "l" if left and not right else ("r" if right and not left else "")
    return (v + h) or None


def state_of(t):
    if t & GHOST_STATES:
        return "ghost"
    if t & DOWN_STATES:
        return "down"
    if t & LIGHT_STATES:
        return "light"
    if t & ACTIVE_STATES:
        return "active"
    return "normal"


# DESIGN.md "one designed object": every piece of the game's chrome is either
# redrawn in our style (square corners, as DESIGN.md §6 picks) or neutralized
# (transparent). Default chrome is never left next to ours. Icons and pictures
# are content and stay.
#
# Chrome whose official image is almost entirely empty (no visible pixels at
# all, not merely translucent) is a decorative overlay (glow, filigree frame):
# redrawing it as a block would cover content, so it is neutralized instead.
# Translucent backgrounds (e.g. chat boxes) are fully covered and get redrawn.
MOSTLY_EMPTY = 0.15
ORNAMENT = {"adorn", "ornament", "ornate", "curl", "filigree", "flourish", "glow", "shine",
            "sparkle", "banner", "crown", "endcap", "decoration", "deco", "trim", "flare"}


# Functional pieces are never neutralized, whatever their name says.
FUNCTIONAL = ("button", "toggle", "slot", "hook", "slider", "check", "tab")


def classify(name, w, h, covered=1.0):
    kind = classify_by_name(name, w, h)
    low = name.lower()
    if kind is None:
        t = tokens(name)
        if (t & ORNAMENT and not t & SKIP and "vitals" not in low and "chargen" not in low
                and "icon" not in low and not any(f in low for f in FUNCTIONAL) and w > 0 and h > 0):
            return ("clear",)
        return None
    if kind[0] in ("panel", "edge", "titlebar") and covered < MOSTLY_EMPTY and not any(f in low for f in FUNCTIONAL):
        return ("clear",)
    return kind


# Chrome the word rules miss, found by checking which unmapped official images
# are predominantly blue (an average-colour statistic, no pixels copied).
EXTRA = [
    # The blue glow layer over every text button (element TextButton_Highlight_l/r,
    # found in the pack's SkinData.json). The name says "buynow", but it isn't store art.
    (re.compile(r"^buynow_button_highight_(l_)?(small|ghost)$", re.I), "clear"),
    (re.compile(r"^bluebox_(tl|tr|bl|br|t|b|l|r)$", re.I), "edge"),
    (re.compile(r"^bluebox_c$|^blue_50$|statbox", re.I), "panel"),
    (re.compile(r"toggle_button|role_button|^configbutton|iatrackbutton|guild_button_changeview"
                r"|micro_button|applybutton|^dataid_field_|^collection_emote_field_|^allegiance_join_"
                r"|^wallet_flyout_button|^wizard_button", re.I), "button"),
    (re.compile(r"^buttonbar$|horizontal_bar|sortbar|basebar|side_bar|topmenu_list_items"
                r"|permission_(left|right)barend|^collections_header_|^trait_tree_top_bar$|^battle_entry_"
                r"|^confirmbar_|^hidden_dragbar_", re.I), "bar"),
    (re.compile(r"divider_(blue|teal)|^line_horizontal_blue$", re.I), "divider"),
]


def classify_by_name(name, w, h):
    t = tokens(name)
    low = name.lower()
    if w <= 0 or h <= 0:
        return None
    for pattern, kind in EXTRA:
        if pattern.search(name):
            if kind == "edge":
                side = pattern.search(name).group(1).lower()
                return ("edge", {"t": "t", "b": "b", "l": "l", "r": "r",
                                 "tl": "tl", "tr": "tr", "bl": "bl", "br": "br"}[side])
            if kind == "button":
                return ("button", state_of(t), None)
            return (kind,)
    # Arrows (e.g. "uparrow"), character creation ("CharGen") and the game's
    # vitals (the plugin replaces those windows) keep their own art.
    if "arrow" in low or "chargen" in low or "vitals" in low:
        return None
    if "letterbox" in t:
        return ("clear",) if "overlay" in t or "glass" in t else ("toolbar",)
    if t & SKIP and not (t & {"background", "backgrounds", "bg", "money"}):
        return None
    if t & {"selection", "select", "selectable"}:
        return ("selection", state_of(t))
    if t & {"scrollbar", "scroll"}:
        return ("thumb",) if t & {"thumb", "slider", "knob"} else ("track",)
    if t & {"divider", "separator"}:
        return ("divider",)
    if t & {"title", "titlebar", "header"}:
        return ("titlebar",)
    if "tab" in t:
        return ("tab", state_of(t), side_of(t))
    if "textbutton" in t or "im" in t and "button" in t or ("button" in t and t & {"left", "mid", "right"}):
        return ("button", state_of(t), side_of(t) or ("" if "mid" in t else None))
    if t & {"button", "buttons"} and t & {"blue", "gold", "silver", "text", "generic", "base"}:
        # Plain coloured buttons (e.g. the blue "Enhance Character") get ours.
        return ("button", state_of(t), None)
    if t & {"button", "buttons"}:
        return None  # buttons with their own picture
    side = side_of(t)
    if side is not None and t & FRAMEISH and (len(side) == 2 or min(w, h) <= 48):
        return ("edge", side)
    if t & BACKGROUND or (t & FRAMEISH and w >= 48 and h >= 48):
        return ("panel",)
    return None


# --- drawing ---------------------------------------------------------------

class Grain:
    """One big tileable grain texture; panels are cut from it (fast)."""
    SIZE = 512

    def __init__(self):
        rng = random.Random(42)
        n = self.SIZE
        big, mid = gt.value_noise(n, n, 64, rng), gt.value_noise(n, n, 16, rng)
        self.v = [[0.65 * big[y][x] + 0.35 * mid[y][x] + (rng.random() - 0.5) * 0.06
                   for x in range(n)] for y in range(n)]

    def at(self, x, y):
        return self.v[y % self.SIZE][x % self.SIZE]


def mix(a, b, t):
    return (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t)


def panel(grain, w, h, alpha=0.94, ox=0, oy=0, base=BROWN, light=BROWN_LIGHT):
    img = gt.Image(w, h)
    px = img.px
    for y in range(h):
        row = y * w
        for x in range(w):
            n = grain.at(x + ox, y + oy)
            c = mix(base, light, max(0.0, min(1.0, n * 0.6)))
            px[row + x] = (c[0], c[1], c[2], alpha)
    return img


def trim(img, sides, depth=TRIM):
    """Bevelled gold line along the given sides (a string of t/b/l/r)."""
    w, h = img.w, img.h
    for d in range(min(depth + 1, w, h)):
        color = GOLD_LIGHT if d == 0 else (GOLD if d == 1 else GOLD_DARK)
        if "t" in sides:
            for x in range(w): img.set(x, d, color, 1.0)
        if "b" in sides:
            for x in range(w): img.set(x, h - 1 - d, color, 1.0)
        if "l" in sides:
            for y in range(h): img.set(d, y, color, 1.0)
        if "r" in sides:
            for y in range(h): img.set(w - 1 - d, y, color, 1.0)
    return img


def gradient(w, h, top, bottom, alpha=0.96):
    img = gt.Image(w, h)
    for y in range(h):
        c = mix(top, bottom, y / max(1, h - 1))
        for x in range(w):
            img.px[y * w + x] = (c[0], c[1], c[2], alpha)
    return img


STATE_COLORS = {
    "normal": ((0.24, 0.18, 0.11), (0.13, 0.10, 0.06)),
    "light": ((0.36, 0.28, 0.16), (0.20, 0.15, 0.09)),
    "down": ((0.10, 0.075, 0.05), (0.20, 0.15, 0.09)),
    "active": ((0.42, 0.33, 0.18), (0.24, 0.18, 0.10)),
    "ghost": ((0.22, 0.21, 0.20), (0.14, 0.13, 0.12)),
}


def draw(kind, w, h, grain):
    k = kind[0]
    if k == "clear":
        return gt.Image(w, h)  # fully transparent
    if k == "toolbar":
        # Subtle: a dark wash that fades out towards the top, no slab or line,
        # so the toolbar icons sit on the world like a modern HUD.
        if w < 64:
            return gt.Image(w, h)
        img = gt.Image(w, h)
        for y in range(h):
            a = 0.70 * (y / max(1, h - 1)) ** 1.5
            for x in range(w):
                img.px[y * w + x] = (BROWN[0], BROWN[1], BROWN[2], a)
        return img
    if k == "panel":
        return panel(grain, w, h, ox=w * 7, oy=h * 3)
    if k == "edge":
        side = kind[1]
        return trim(panel(grain, w, h, ox=w, oy=h), side.replace("t", "t").replace("b", "b"))
    if k == "titlebar":
        img = gradient(w, h, (0.24, 0.18, 0.11), BROWN)
        for d in range(min(2, h)):
            for x in range(w):
                img.set(x, h - 1 - d, GOLD if d == 0 else GOLD_DARK, 1.0)
        return img
    if k in ("tab", "button"):
        state, side = kind[1], kind[2]
        top, bottom = STATE_COLORS[state]
        img = gradient(w, h, top, bottom)
        edges = "tb" if k == "button" else "t"
        if side in ("l", "tl", "bl") or side is None:
            edges += "l"
        if side in ("r", "tr", "br") or side is None:
            edges += "r"
        img = trim(img, edges, depth=1)
        if state == "ghost":
            for i, p in enumerate(img.px):
                g = (p[0] + p[1] + p[2]) / 3
                img.px[i] = (g, g, g, p[3] * 0.8)
        return img
    if k == "bar":
        # Strips and button bars: the title-bar gradient, calm, with a bronze line.
        img = gradient(w, h, (0.20, 0.155, 0.10), (0.13, 0.10, 0.07))
        for x in range(w):
            img.set(x, h - 1, GOLD_DARK, 1.0)
        return img
    if k == "selection":
        # Calm in lists (DESIGN.md §6: no strong surfaces behind text); clearer when hovered or picked.
        a = 0.32 if kind[1] in ("light", "active", "down") else 0.10
        img = gt.Image(w, h)
        for y in range(h):
            for x in range(w):
                img.px[y * w + x] = (GOLD_LIGHT[0], GOLD_LIGHT[1], GOLD_LIGHT[2], a)
        return trim(img, "tb", depth=0)
    if k == "track":
        return trim(panel(grain, w, h, alpha=0.9, base=(0.05, 0.035, 0.025), light=BROWN), "lr", depth=0)
    if k == "thumb":
        return trim(gradient(w, h, GOLD, GOLD_DARK, alpha=1.0), "tblr", depth=0)
    if k == "divider":
        img = gt.Image(w, h)
        y = h // 2
        for x in range(w):
            fade = min(1.0, min(x, w - 1 - x) / max(1, w * 0.15))
            img.set(x, y, GOLD, fade)
            if y + 1 < h:
                img.set(x, y + 1, GOLD_DARK, fade * 0.8)
        return img
    raise ValueError(k)


def load_assets():
    out = []
    with open(ASSETS, encoding="utf-8") as f:
        for line in f:
            if line.startswith("#") or not line.strip():
                continue
            parts = line.rstrip("\n").split("\t")
            covered = float(parts[5]) if len(parts) > 5 else 1.0
            out.append((parts[0], int(parts[1]), int(parts[2]), covered))
    return out


def write_definition(names):
    lines = ['<?xml version="1.0" encoding="UTF-8"?>',
             "<!-- Generated by art-src/generate_skin.py from art-src/skin_assets.tsv. Do not edit by hand. -->",
             "<opt>",
             '  <SkinName Name="A Modern LOTRO UI"></SkinName>']
    for name in names:
        lines.append('  <Mapping ArtAssetID="%s" FileName="%s.tga"></Mapping>' % (name, name))
    lines.append("</opt>")
    with open(os.path.join(SKIN, "SkinDefinition.xml"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines) + "\n")


def plan():
    """(name, w, h, kind) for every asset we replace."""
    out = []
    for name, w, h, covered in load_assets():
        kind = classify(name, w, h, covered)
        if kind is not None:
            out.append((name, w, h, kind))
    return out


def main():
    only_plan = "--plan" in sys.argv
    items = plan()
    counts = {}
    for _, _, _, kind in items:
        counts[kind[0]] = counts.get(kind[0], 0) + 1
    print("replacing %d of %d assets: %s" % (len(items), len(load_assets()),
          ", ".join("%s %d" % kv for kv in sorted(counts.items()))))
    if only_plan:
        for name, w, h, kind in items:
            print("%s\t%dx%d\t%s" % (name, w, h, " ".join(str(k) for k in kind)))
        return
    os.makedirs(SKIN, exist_ok=True)
    for old in os.listdir(SKIN):
        if old.lower().endswith(".tga"):
            os.remove(os.path.join(SKIN, old))
    grain = Grain()
    for i, (name, w, h, kind) in enumerate(items):
        gt.write_tga(draw(kind, w, h, grain), name, folder=SKIN)
        if (i + 1) % 200 == 0:
            print("  %d / %d" % (i + 1, len(items)))
    write_definition([name for name, _, _, _ in items])
    print("wrote %d skin images and SkinDefinition.xml to %s" % (len(items), SKIN))


if __name__ == "__main__":
    main()
