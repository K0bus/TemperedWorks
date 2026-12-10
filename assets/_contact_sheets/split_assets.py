"""Split the 16 AI-generated sheets into individual icons, rename and sort them.

Method: the sheets are regular grids, so each sheet is cut by projection bands
(ink rows first, then ink columns inside each row). The smallest gap size that
gives exactly the expected count is used. Nothing is executed from the sheets.

Run with: python3 -I split_assets.py
"""
import csv
import os

import numpy as np
from PIL import Image, ImageDraw

SRC = "/tmp/claude-1000/-home-k0bus-dev-perso-wow-addons-TemperedWorks/734d2842-8b94-41b9-8707-208c9e447083/images"
OUT = "/home/k0bus/dev/perso/wow-addons/TemperedWorks/assets"
PREVIEW = "/tmp/claude-1000/s/994268366671/scratchpad/previews"

PROFESSIONS = [
    "171_alchemy", "164_blacksmithing", "333_enchanting", "202_engineering", "182_herbalism",
    "773_inscription", "755_jewelcrafting", "165_leatherworking", "186_mining", "393_skinning",
    "197_tailoring", "794_archaeology", "185_cooking", "356_fishing", "129_first_aid",
]
UI = [
    "menu_sliders", "settings_gear", "close", "arrow_back",
    "arrow_forward", "chevron_up", "chevron_down", "plus",
    "minus", "search", "refresh", "home",
]
STATUS = [
    "check", "warning", "error", "info",
    "help", "notify_bell", "lock_closed", "lock_open",
    "favorite_star", "heart", "eye_show", "eye_hide",
]
NAV = [
    "advisor_hood", "money_bag", "notebook_tag", "treasure_map",
    "chat_wing", "calendar", "clock", "funnel_drop",
    "sort_arrows", "download", "upload", "open_external",
]
ACTIONS = [
    "edit_pencil", "delete_trash", "duplicate", "save_disk",
    "power", "exit_door", "codex_book", "sliders",
    "grid_layout", "image", "link_chain", "share_nodes",
]
FRAMES = [
    "frame_large", "frame_medium", "frame_tall",
    "bar_wide", "bar_short", "panel_small",
    "badge_square", "plate_small", "plate_thin",
]
FANTASY = [
    "knight_helm", "spellbook_star", "talent_tree", "quest_scroll",
    "shield_wings", "swords_crest", "horse_mount", "banner_guild",
    "skull_tome", "winged_chest", "settings_gear_sliders", "help_lifebuoy",
]
WIDGETS = [
    "corner_frame", "tooltip_card", "cooking_potion", "compass",
    "nav_arrow", "progress_sword", "progress_sparkle", "grid_sparkle",
    "button_grid", "roster_bars", "chat_tabs", "broom",
    "slider_toggle", "scroll_bell", "ribbon_banner", "bars_list",
    "shield_progress", "sparkle_ring", "bell_shield", "timer_dial",
    "anvil_timer", "tracking_search", "growth_bar", "book_compass",
    "cards_compass", "map_signpost", "tome_skull", "gate_key",
    "checklist_scroll", "book_quill", "owl_tome", "compass_rose",
    "node_tree", "hammer_book", "shield_sword", "armor",
    "chest_coins", "backpack", "eye_hidden", "gavel",
]
CONTROLS = [
    "input_text", "input_search", "dropdown", "stepper",
    "slider", "progress_knob", "toggle_off", "toggle_on",
    "checkbox_off", "checkbox_on", "radio_off", "radio_on",
    "segmented", "spinner", "textarea", "button_ornate",
]

# (sheet number, category, variant, cols, rows, names). variant None = no colour twin.
SHEETS = [
    (1, "professions", "navy", 5, 3, PROFESSIONS),
    (11, "professions", "white", 5, 3, PROFESSIONS),
    (2, "ui", "navy", 4, 3, UI),
    (7, "ui", "white", 4, 3, UI),
    (3, "status", "navy", 4, 3, STATUS),
    (8, "status", "white", 4, 3, STATUS),
    (4, "nav", "navy", 4, 3, NAV),
    (9, "nav", "white", 4, 3, NAV),
    (5, "actions", "navy", 4, 3, ACTIONS),
    (10, "actions", "white", 4, 3, ACTIONS),
    (6, "frames", None, 3, 3, FRAMES),
    (12, "fantasy", "white", 4, 3, FANTASY),
    (16, "fantasy", "navy", 4, 3, FANTASY),
    (13, "widgets", "navy", 8, 5, WIDGETS),
    (14, "widgets", "white", 8, 5, WIDGETS),
    (15, "controls", None, 4, 4, CONTROLS),
]

ALPHA_INK = 10       # sheets are RGBA on a transparent background: alpha > this is ink
MIN_INK = 2          # a row/column needs this many ink pixels to count as occupied
GAPS = (2, 4, 6, 8, 10, 14, 18, 24, 30)  # candidate merge distances, smallest first
PAD = 4


def runs(on, min_gap):
    """Contiguous True runs of a 1-D boolean array; runs closer than min_gap are merged."""
    idx = np.flatnonzero(on)
    if idx.size == 0:
        return []
    breaks = np.flatnonzero(np.diff(idx) > 1)
    starts = np.r_[idx[0], idx[breaks + 1]]
    ends = np.r_[idx[breaks], idx[-1]]
    merged = [[int(starts[0]), int(ends[0])]]
    for s, e in zip(starts[1:], ends[1:]):
        if s - merged[-1][1] - 1 < min_gap:
            merged[-1][1] = int(e)
        else:
            merged.append([int(s), int(e)])
    return merged


def cut(ink, cols, rows, gap):
    """Return the boxes for a cols x rows grid at this gap, or None if the counts differ."""
    row_bands = runs(ink.sum(axis=1) >= MIN_INK, gap)
    if len(row_bands) != rows:
        return None
    boxes = []
    for y0, y1 in row_bands:
        band = ink[y0:y1 + 1]
        col_bands = runs(band.sum(axis=0) >= MIN_INK, gap)
        if len(col_bands) != cols:
            return None
        for x0, x1 in col_bands:
            ys, xs = np.nonzero(ink[y0:y1 + 1, x0:x1 + 1])
            boxes.append((x0 + int(xs.min()), y0 + int(ys.min()),
                          x0 + int(xs.max()) + 1, y0 + int(ys.max()) + 1))
    return boxes


def segment(rgba, cols, rows):
    ink = rgba[:, :, 3] > ALPHA_INK
    for gap in GAPS:
        boxes = cut(ink, cols, rows, gap)
        if boxes is not None:
            return boxes, gap
    return None, None


def main():
    os.makedirs(OUT, exist_ok=True)
    os.makedirs(PREVIEW, exist_ok=True)
    manifest = []
    seen = set()
    failures = []

    for sheet, category, variant, cols, rows, names in SHEETS:
        expected = cols * rows
        assert len(names) == expected, (sheet, len(names), expected)
        rgba = np.asarray(Image.open(os.path.join(SRC, f"{sheet}.webp")).convert("RGBA"))
        boxes, gap = segment(rgba, cols, rows)
        if boxes is None:
            failures.append(sheet)
            print(f"!! sheet {sheet}: could not cut {cols}x{rows} at any gap in {GAPS}")
            continue

        folder = os.path.join(OUT, category, variant) if variant else os.path.join(OUT, category)
        os.makedirs(folder, exist_ok=True)
        h, w = rgba.shape[:2]
        thumbs = []
        for idx, (name, (x0, y0, x1, y1)) in enumerate(zip(names, boxes)):
            key = (folder, name)
            assert key not in seen, f"duplicate name {key}"
            seen.add(key)
            crop = Image.fromarray(rgba[max(0, y0 - PAD):min(h, y1 + PAD), max(0, x0 - PAD):min(w, x1 + PAD)])
            path = os.path.join(folder, f"{name}.png")
            crop.save(path)
            manifest.append({
                "sheet": sheet, "category": category, "variant": variant or "",
                "position": f"r{idx // cols + 1}c{idx % cols + 1}", "name": name,
                "file": os.path.relpath(path, OUT), "width": crop.width, "height": crop.height,
                "gap_px": gap,
            })
            t = Image.new("RGBA", crop.size, (255, 255, 255, 255))
            t.alpha_composite(crop)
            t = t.convert("RGB")
            t.thumbnail((140, 140))
            thumbs.append((name, t))

        cell_w, cell_h = 160, 176
        contact = Image.new("RGB", (cell_w * cols, cell_h * rows), (255, 255, 255))
        draw = ImageDraw.Draw(contact)
        for i, (name, t) in enumerate(thumbs):
            cx, cy = (i % cols) * cell_w, (i // cols) * cell_h
            contact.paste(t, (cx + (cell_w - t.width) // 2, cy + 4 + (140 - t.height) // 2))
            draw.text((cx + 4, cy + 152), name, fill=(0, 0, 0))
        contact.save(os.path.join(PREVIEW, f"sheet_{sheet:02d}_{category}_{variant or 'x'}.png"))
        print(f"ok sheet {sheet:2d} -> {os.path.relpath(folder, OUT)}  {expected} pieces (gap {gap})")

    with open(os.path.join(OUT, "manifest.csv"), "w", newline="", encoding="utf-8") as fh:
        writer = csv.DictWriter(fh, fieldnames=list(manifest[0].keys()))
        writer.writeheader()
        writer.writerows(manifest)
    print(f"\n{len(manifest)} icons written, failed sheets: {failures or 'none'}")


if __name__ == "__main__":
    main()
