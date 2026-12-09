#!/usr/bin/env bash
# Export STLs + previews for every model, then regenerate README.md.
#
#   ./scripts/build.sh                       # all models, all scales
#   SCALES="50" ./scripts/build.sh           # only 1:50
#   ./scripts/build.sh models/residential/bed_queen   # one model
#   README_ONLY=1 ./scripts/build.sh         # just regenerate README
#   NO_README=1 ./scripts/build.sh ...       # skip README regeneration
#
# Needs openscad (and xvfb-run on headless machines for PNG previews).
set -euo pipefail
cd "$(dirname "$0")/.."

SCALES="${SCALES:-200 100 50}"
OSC=(openscad)
if [ -z "${DISPLAY:-}" ] && command -v xvfb-run >/dev/null; then
  PNG_OSC=(xvfb-run -a openscad)
else
  PNG_OSC=(openscad)
fi
CAM="--camera=0,0,0,55,0,30,0 --viewall --autocenter --projection=p --colorscheme=Tomorrow --imgsize=600,600"

if [ $# -gt 0 ]; then dirs=("$@"); else mapfile -t dirs < <(find models -mindepth 2 -maxdepth 2 -type d | sort); fi

if [ -z "${README_ONLY:-}" ]; then
  for d in "${dirs[@]}"; do
    d="${d%/}"; item="$(basename "$d")"; src="$d/$item.scad"
    [ -f "$src" ] || { echo "skip $d (no $item.scad)"; continue; }
    # Optional "// @scales: 50 100" line limits which scales a model exports.
    only="$(sed -n 's|^// *@scales: *||p' "$src" | head -1)"
    for s in $SCALES; do
      if [ -n "$only" ] && ! grep -qw "$s" <<<"$only"; then continue; fi
      echo "== $item 1:$s"
      # Optional "// @parts: trunk tier1 ..." line: a multi-part kit. Each part
      # exports as <item>_<part>_1-<s>.stl via -D PART="<part>". Previews use
      # the default PART ("all", i.e. assembled).
      parts="$(sed -n 's|^// *@parts: *||p' "$src" | head -1)"
      if [ -n "$parts" ]; then
        for p in $parts; do
          "${OSC[@]}" -q -D "SCALE=$s" -D "PART=\"$p\"" -o "$d/${item}_${p}_1-$s.stl" "$src"
        done
      else
        "${OSC[@]}" -q -D "SCALE=$s" -o "$d/${item}_1-$s.stl" "$src"
      fi
      if [ "$s" = 50 ];  then "${PNG_OSC[@]}" -q -D "SCALE=$s" -D PREVIEW=true $CAM --render -o "$d/preview.png" "$src"; fi
      if [ "$s" = 200 ]; then "${PNG_OSC[@]}" -q -D "SCALE=$s" -D PREVIEW=true $CAM --render -o "$d/preview_small.png" "$src"; fi
    done
  done
fi

[ -n "${NO_README:-}" ] && exit 0
python3 - <<'PY'
import os, re, glob
CATS = [("residential", "Residential"),
        ("kitchen_bath", "Kitchen & Bath"),
        ("people_entourage", "People & Entourage"),
        ("decor", "Shelf Decor & Accessories"),
        ("school", "School"),
        ("arena", "Tactical Arena"),
        ("gym", "Gym"),
        ("pool", "Pool & Patio"),
        ("office_industrial", "Office, Commercial & Industrial")]
COLS = 4

def name_of(d):
    item = os.path.basename(d)
    try:
        m = re.search(r"//\s*@name:\s*(.+)", open(f"{d}/{item}.scad").read())
        if m: return m.group(1).strip()
    except OSError: pass
    return item.replace("_", " ").title()

def grid(cells):
    if not cells: return "_coming soon_\n"
    rows = ["<table>"]
    for i in range(0, len(cells), COLS):
        rows.append("<tr>")
        rows += cells[i:i+COLS]
        rows.append("</tr>")
    rows.append("</table>")
    return "\n".join(rows) + "\n"

def needs_supports(d):
    item = os.path.basename(d)
    try: return "@supports" in open(f"{d}/{item}.scad").read()
    except OSError: return False

def cell(d, img):
    tag = " <sub>(supports)</sub>" if needs_supports(d) else ""
    return (f'  <td align="center" width="25%"><img src="{d}/{img}" width="160"><br>'
            f'<a href="{d}">{name_of(d)}</a>{tag}</td>')

out = open("README.md").read().split("<!-- GENERATED -->")[0].rstrip() + "\n\n<!-- GENERATED -->\n"
SMALL_MAX = 8   # 1:200 examples shown, picked round-robin across categories
small_by_cat = []
for key, title in CATS:
    ds = sorted(d for d in glob.glob(f"models/{key}/*") if os.path.isdir(d))
    big = [cell(d, "preview.png") for d in ds if os.path.exists(f"{d}/preview.png")]
    small_by_cat.append([cell(d, "preview_small.png") for d in ds if os.path.exists(f"{d}/preview_small.png")])
    out += f"\n## {title}\n{grid(big)}"
small = []
while len(small) < SMALL_MAX and any(small_by_cat):
    for lst in small_by_cat:
        if lst and len(small) < SMALL_MAX: small.append(lst.pop(0))
def scene_cells(paths, label):
    return [f'  <td align="center" width="25%"><img src="{p}" width="200"><br>{label(p)}</td>' for p in paths]
stem = lambda p: os.path.splitext(os.path.basename(p))[0]
scenes = sorted(glob.glob("docs/scenes/*.png"))
# seated_*.png are static fit renders (not made by scenes.py): a seated pose on
# the furniture it was sized for. Shown in their own section.
seated = [p for p in scenes if stem(p).startswith("seated_")]
shelves = [p for p in scenes if p not in seated]
if shelves:
    out += ("\n## Mix & match\nShelving prints empty. Books, decor and pallet loads are separate "
            "pieces sized to drop into any slot, so you can restyle a shelf like a toy. "
            "Regenerate with `python3 scripts/scenes.py`.\n\n"
            + grid(scene_cells(shelves, lambda p: stem(p).replace("_", " ").title())))
SEATED = {"bar_stool": "On a bar stool", "bed_edge": "On the edge of a bed",
          "sleeping_bed": "Sleeping in bed", "sofa_lounging": "Lounging on the sofa",
          "thinking_dining_chair": "Thinking, on a dining chair", "toilet": "On the toilet"}
if seated:
    out += ("\n## Seated figures on real furniture\nThe sitting and lying poses are sized to the "
            "seat heights of the furniture in this set, so they sit (or sleep) right on it. "
            "These are fit-check renders.\n\n"
            + grid(scene_cells(seated, lambda p: SEATED.get(stem(p)[7:], stem(p)[7:].replace("_", " ").capitalize()))))
out += ("\n## Small-scale examples (1:200)\nAt 1:100 and 1:200, models are simplified "
        "to blocks so they print cleanly with a 0.4 mm nozzle. A few are prebuilt at 1:200; "
        "build any other model at that scale with `SCALES=\"200\" ./scripts/build.sh models/<category>/<item>`.\n\n" + grid(small))
if os.path.exists("docs/EXTERNAL_MODELS.md"):
    out += "\n## More models elsewhere\nLinks to other people's STLs (not stored here): [docs/EXTERNAL_MODELS.md](docs/EXTERNAL_MODELS.md).\n"
out += ("\n## Building\n```bash\n"
        "SCALES=\"50\" ./scripts/build.sh                     # STLs + previews + README (1:50 only)\n"
        "./scripts/build.sh models/residential/bed_queen     # one model, all scales\n"
        "README_ONLY=1 ./scripts/build.sh                    # just regenerate this README\n"
        "python3 scripts/check.py                            # printability check of every STL\n"
        "python3 scripts/scenes.py                           # re-render the mix & match scenes\n"
        "```\nNeeds OpenSCAD (and `xvfb-run` on headless Linux for previews); "
        "`check.py` and `scenes.py` also need Python `trimesh` (`pip install trimesh scipy networkx`).\n")
open("README.md", "w").write(out)
print("README.md updated")
PY
