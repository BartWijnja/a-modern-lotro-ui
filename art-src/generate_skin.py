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
import skin_art as art

ROOT = gt.ROOT
SKIN = os.path.join(ROOT, "ui", "skins", "AModernLotroUI")
ASSETS = os.path.join(ROOT, "art-src", "skin_assets.tsv")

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
    top = bool(t & {"top", "upper", "tc", "topmid", "tl", "tr", "topleft", "topright", "upperleft", "upperright"})
    bottom = bool(t & {"bottom", "lower", "bc", "bottommid", "bl", "br", "bottomleft", "bottomright",
                       "lowerleft", "lowerright"})
    left = bool(t & {"left", "l", "ml", "tl", "bl", "midleft", "topleft", "bottomleft", "upperleft",
                     "lowerleft"})
    right = bool(t & {"right", "r", "mr", "tr", "br", "midright", "topright", "bottomright", "upperright",
                      "lowerright"})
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


HOVER = {"rollover", "mouseover", "hover", "over", "roll", "mouseoverl"}


def button_state(t):
    """(state, primary). On LOTRO buttons "highlighted" marks the primary/default
    button, not the hover state."""
    primary = bool(t & {"highlighted", "highlight", "highight"})
    if t & GHOST_STATES:
        return "ghost", primary
    if t & DOWN_STATES or "press" in t:
        return "down", primary
    if t & HOVER:
        return "light", primary
    return "normal", primary


def tab_state(t):
    """On LOTRO tabs "highlight" marks the selected tab."""
    if t & GHOST_STATES:
        return "ghost"
    if t & {"highlight", "highlighted", "active", "front", "selected", "pressed", "on"}:
        return "active"
    if t & HOVER:
        return "light"
    return "normal"


def button_kind(t, side):
    state, primary = button_state(t)
    return ("button", state, side, primary)


# Pieces recognised by their exact family, checked before the word rules.
# Roles come from the community U50.2 pack's SkinData.json (which UI element
# uses which ArtAssetID): window frames are the Base_Box_Silver pieces, inner
# boxes use InnerShadow/Box_01, the toolbar is ToolbarFieldMain.
SPECIAL = [
    (re.compile(r"^letterbox_bottom_(switchcenter|switch_arrow)", re.I), lambda t: None),
    (re.compile(r"^letterbox_bottom_glass_overlay$", re.I), lambda t: ("clear",)),
    (re.compile(r"^letterbox_bottom(_mc)?$|^letterbox_bottom_.*cap$", re.I), lambda t: ("toolbar",)),
    (re.compile(r"^box_(silver|gold)_", re.I), lambda t: ("window_edge", side_of(t))),
    (re.compile(r"^innershadow_", re.I), lambda t: ("shadow_edge", side_of(t))),
    (re.compile(r"^panel_border$", re.I), lambda t: ("line",)),
    (re.compile(r"^black_translucent$", re.I), lambda t: ("inset_fill",)),
    (re.compile(r"^base_box_titlebar_(left|right|top)", re.I),
     lambda t: ("plaque", "l" if "left" in t else ("r" if "right" in t else "m"))),
    (re.compile(r"social_panel_list_elements_|questtrackerwindow_questentry_", re.I),
     lambda t: ("row", "active" if t & {"highlight", "selected"} else button_state(t)[0], side_of(t))),
    (re.compile(r"^quickslot_single_background$", re.I), lambda t: ("slot", None)),
    (re.compile(r"^quickslot_background_pet$", re.I), lambda t: ("slot", 35)),
    (re.compile(r"^contextualquickslot_", re.I), lambda t: ("bar",)),
    # Chrome buttons that were blue pictures get our own symbols.
    (re.compile(r"^start_menu_(normal|pressed|rollover)$", re.I),
     lambda t: ("glyph", "menu", button_state(t)[0])),
    (re.compile(r"^titlebar_x_2(_mouseover|_pressed)?(_mp)?$|^im_button_close_(normal|pressed|rollover)$", re.I),
     lambda t: ("glyph", "close", button_state(t)[0])),
    # Store (mtx) and other blue text buttons: our button, the store ones with
    # the gold "primary" edge so they stay recognisable (author's request:
    # no LOTRO blue left, 2026-12-11).
    (re.compile(r"^buynow_button_highight(_l)?(_medium)?$", re.I), lambda t: ("clear",)),
    (re.compile(r"^buynow_button_skinny_|^character_panel_mtx_menu_(button|flyout_button_base)_(normal|pressed"
                r"|highlight|rollover)|^itemadvancement_relicforge_mtx_menu_(button|flyout_button_base)_(normal"
                r"|pressed|highlight|rollover)$|^wallet_(upsell|perks)_button_|^buttonmount_points(mtx|refund)",
                re.I),
     lambda t: ("button", button_state(t)[0], side_of(t) if t & {"left", "right"} else
                ("" if "mid" in t else None), True)),
    (re.compile(r"^button_rename(_|$)|^buttonmount_slot\d|^im_button_close_highlight_active$", re.I),
     lambda t: button_kind(t, None)),
    (re.compile(r"^button_mount_dismount_(left|middle|right)_", re.I),
     lambda t: button_kind(t, "l" if "left" in t else ("r" if "right" in t else ""))),
    (re.compile(r"^mount_barcatagory$", re.I), lambda t: ("bar",)),
    # Bag slots: 5 x 4 cells of 32 px on a 35 px pitch starting at 3 px (measured from the
    # official grid's shape).
    (re.compile(r"^inv_backpack_slots$", re.I), lambda t: ("grid", 35, 32, 3, 5, 4)),
    # "Base_Box_Silver_BlueGradient_CenterOverlay": a translucent layer over window
    # backgrounds; ours is a warm top light.
    (re.compile(r"^base_box_center_silver_gradient$", re.I), lambda t: ("top_light",)),
]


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
    for pattern, make in SPECIAL:
        if pattern.search(name):
            return make(t)
    for pattern, kind in EXTRA:
        if pattern.search(name):
            if kind == "edge":
                side = pattern.search(name).group(1).lower()
                return ("edge", {"t": "t", "b": "b", "l": "l", "r": "r",
                                 "tl": "tl", "tr": "tr", "bl": "bl", "br": "br"}[side])
            if kind == "button":
                return button_kind(t, None)
            return (kind,)
    # Arrows (e.g. "uparrow"), character creation ("CharGen") and the game's
    # vitals (the plugin replaces those windows) keep their own art.
    if "arrow" in low or "chargen" in low or "vitals" in low:
        return None
    if "letterbox" in t:
        return None
    if t & SKIP and not (t & {"background", "backgrounds", "bg", "money"}):
        return None
    if t & {"selection", "select", "selectable"}:
        return ("selection", state_of(t))
    if t & {"scrollbar", "scroll"}:
        if t & {"thumb", "slider", "knob"}:
            return ("thumb", button_state(t)[0] == "light", side_of(t) or "")
        return ("track",)
    if t & {"divider", "separator"}:
        return ("divider",)
    if t & {"title", "titlebar", "header"}:
        return ("titlebar",)
    if "tab" in t:
        return ("tab", tab_state(t), side_of(t))
    if "textbutton" in t or "im" in t and "button" in t or ("button" in t and t & {"left", "mid", "right"}):
        return button_kind(t, side_of(t) or ("" if "mid" in t else None))
    if t & {"button", "buttons"} and t & {"blue", "gold", "silver", "text", "generic", "base"}:
        # Plain coloured buttons get ours.
        return button_kind(t, None)
    if t & {"button", "buttons"}:
        return None  # buttons with their own picture
    side = side_of(t)
    if side is not None and t & FRAMEISH and (len(side) == 2 or min(w, h) <= 48):
        return ("edge", side)
    if t & BACKGROUND or (t & FRAMEISH and w >= 48 and h >= 48):
        return ("panel",)
    return None


# Drawing lives in skin_art.py.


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
    grain = art.Grain()
    for i, (name, w, h, kind) in enumerate(items):
        gt.write_tga(art.draw(kind, w, h, grain), name, folder=SKIN)
        if (i + 1) % 200 == 0:
            print("  %d / %d" % (i + 1, len(items)))
    write_definition([name for name, _, _, _ in items])
    print("wrote %d skin images and SkinDefinition.xml to %s" % (len(items), SKIN))


if __name__ == "__main__":
    main()
