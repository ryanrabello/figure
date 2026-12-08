#!/usr/bin/env python3
"""Render "mix & match" scene photos of modular shelving for the README.

    python3 scripts/scenes.py        # writes docs/scenes/*.png

Each part's 1:50 STL is exported upright (-D PREVIEW=true) to .scene_cache/,
moved so its bounding box starts at the origin, then placed in real inches.
The scene is rendered in OpenSCAD preview mode so the colours show.
Needs openscad, xvfb-run and trimesh.
"""
import os, subprocess, trimesh

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(ROOT)
CACHE, OUT = ".scene_cache", "docs/scenes"
os.makedirs(CACHE, exist_ok=True); os.makedirs(OUT, exist_ok=True)
IN = 25.4 / 50
size = {}

def part(path):
    """Return the cached, origin-aligned upright STL for models/<path>."""
    item = os.path.basename(path)
    out = f"{CACHE}/{item}.stl"
    if item not in size:
        if not os.path.exists(out):
            subprocess.run(["openscad", "-q", "-D", "SCALE=50", "-D", "PREVIEW=true",
                            "-o", out, f"models/{path}/{item}.scad"], check=True)
            m = trimesh.load(out); m.apply_translation(-m.bounds[0]); m.export(out)
        size[item] = trimesh.load(out).extents / IN
    return out

WOOD, STEEL, BLUE = "#b98a5e", "#e0782a", "#4a7fc1"
BOOKS = ["#8e3b46", "#2f5d62", "#d8a03a", "#5b4b8a", "#3e6b48", "#c4553a"]

def scene(name, items, cam):
    lines = []
    for path, x, y, z, col in items:
        f = part(path)
        lines.append(f'color("{col}") translate([{x*IN:.3f},{y*IN:.3f},{z*IN:.3f}]) import("{os.path.abspath(f)}");')
    scad = f"{CACHE}/{name}.scad"
    open(scad, "w").write("\n".join(lines) + "\n")
    subprocess.run(["xvfb-run", "-a", "openscad", "-q", "--preview", f"--camera={cam}",
                    "--viewall", "--autocenter", "--projection=p", "--colorscheme=Tomorrow",
                    "--imgsize=900,1000", "-o", f"{OUT}/{name}.png", scad], check=True)
    print("scene", name)

# --- bookcase: openings are SHELF_OPEN_* (33 x 12.5 x 11) at 1:50 --------
T = max(0.75, 0.8 / IN)              # panel thickness at 1:50 (mf(0.75))
BASE = 1.5 + T
def shelf_z(i): return BASE + i * (12.5 + T)

def fill(row, i, items, gap=1.0):
    """Line items up along shelf i from left, centred front-to-back."""
    x = T + 0.5
    for path, col in row:
        part(path); w, d, _ = size[os.path.basename(path)]
        items.append((path, x, (11 - d) / 2, shelf_z(i), col))
        x += w + gap

case = ("residential/bookcase", 0, 0, 0, WOOD)
d = "decor/"
library = [case]
for i, row in enumerate([
        [(d+"books_row", BOOKS[0]), (d+"books_row", BOOKS[1])],
        [(d+"books_bookends", BOOKS[2]), (d+"books_leaning", BOOKS[3])],
        [(d+"books_row_short", BOOKS[4]), (d+"books_row", BOOKS[5]), (d+"books_row_short", BOOKS[0])],
        [(d+"books_leaning", BOOKS[1]), (d+"books_stack", BOOKS[2]), (d+"books_row_short", BOOKS[3])],
        [(d+"books_row", BOOKS[4]), (d+"books_leaning", BOOKS[5])]]):
    fill(row, i, library)

styled = [case]
for i, row in enumerate([
        [(d+"storage_box", "#d9c9a8"), (d+"storage_box", "#d9c9a8")],
        [(d+"books_row_short", BOOKS[0]), (d+"vase_round", BLUE), (d+"plant_small", "#5f8f4e")],
        [(d+"picture_frame", "#333333"), (d+"books_stack", BOOKS[2]), (d+"vase_tall", "#c4553a")],
        [(d+"sculpture", "#9a9a9a"), (d+"books_bookends", BOOKS[3])],
        [(d+"plant_small", "#5f8f4e"), (d+"wall_clock_mantel", WOOD), (d+"vase_round", "#e8e2d0")]]):
    fill(row, i, styled, gap=2.5)

minimal = [case]
for i, row in enumerate([
        [(d+"books_row", BOOKS[1])],
        [],
        [(d+"vase_tall", BLUE), (d+"books_row_short", BOOKS[2])],
        [(d+"plant_small", "#5f8f4e")],
        [(d+"picture_frame", "#333333")]]):
    fill(row, i, minimal, gap=6)

CAM = "0,0,0,70,0,20,0"
scene("bookcase_library", library, CAM)
scene("bookcase_styled", styled, CAM)
scene("bookcase_minimal", minimal, CAM)

# --- pallet rack: openings are RACK_OPEN_* (92 x 44 x 42) at 1:50 --------
P = max(3, 0.8 / IN); BH = max(4, 0.8 / IN); G = max(4, 0.8 / IN)
def deck(i): return G if i == 0 else G + i * (44 + BH)
o = "office_industrial/"
def bay(loads):
    items = [(o+"pallet_rack", 0, 0, 0, STEEL)]
    for i, pair in enumerate(loads):
        for j, (path, col) in enumerate(pair):
            if path: items.append((o+path, P + 4 + j * 44, -3, deck(i), col))
    return items

BOX, WRAP, CRATE, DRUM, SACK, PAL = "#c9a26b", "#cfd8dc", "#a0764a", "#2f6fb0", "#e8dcb8", "#b08a5a"
scene("rack_full", bay([[("pallet_boxes", BOX), ("pallet_wrapped", WRAP)],
                        [("pallet_drums", DRUM), ("pallet_crate", CRATE)],
                        [("pallet_sacks", SACK), ("pallet_boxes", BOX)],
                        [("pallet_wrapped", WRAP), ("pallet_empty", PAL)]]), "0,0,0,70,0,25,0")
scene("rack_mixed", bay([[("pallet_drums", DRUM), (None, None)],
                         [("pallet_empty", PAL), ("pallet_sacks", SACK)],
                         [(None, None), ("pallet_crate", CRATE)],
                         [("pallet_boxes", BOX), (None, None)]]), "0,0,0,70,0,25,0")
