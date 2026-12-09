# Build Plan: Architectural Model Furniture & Figures

Parametric OpenSCAD models of furniture, fixtures, people and entourage for
architecture-school models, exported as FDM-printable STLs.

## Decisions
| Topic | Decision |
|---|---|
| Tooling | OpenSCAD (`.scad` sources) + batch export script |
| Printer | FDM, 0.4 mm nozzle (configurable) |
| Scales | 1:200, 1:100, 1:50 supported. Prebuilt for now: 1:50 for every model, 1:100 for people and tree kits, 1:200 for 8 README examples. Imperial (1:192/1:96/1:48) later, pending friend's info |
| Dimensions | US standards (inches in source, converted to mm) |
| Detail | Scale-driven: abstract/blocky at 1:200 & 1:100, detailed at 1:50 |
| Labels | Debossed text on the underside of **beds only** (`TWIN`, `TWIN XL`, `FULL`, `QUEEN`, `KING`, `CAL KING`), shortened when space is tight (`T`, `TXL`, `F`, `Q`, `K`, `CK`) |
| People | Stylized faceless silhouettes on a base disc, all support-free; `@supports: tree` marks any future pose that needs supports. Seated/lying poses match the seat heights of the collection's furniture; swimmers/floats are cut at the waterline. Dogs from `lib/dog.scad` |
| Edges | Every edge chamfered (`cbox()`/`ccyl()`) |
| Modularity | Shelving prints empty; books, decor and pallet loads drop in. Kits (`@parts`) export one STL per part: stacking trees, arena grid tile + peg-in wall, modular sectional, card table set |
| Directives | `.scad` comment lines: `@name`, `@scales`, `@parts`, `@supports` |
| Output | Source + prebuilt STLs committed; individual items only (no plate bundles) |
| Docs | README: hand-written intro, then a generated image grid per category (1:50 renders), mix & match scenes, seated-fit renders, small-scale (1:200) examples, link to `docs/EXTERNAL_MODELS.md` |

## Printability rules (0.4 mm nozzle)
- Minimum wall / feature: **0.8 mm** (2 perimeters). Anything thinner is thickened
  or dropped at that scale.
- Minimum gap/slot: 0.4 mm.
- Flat bottom on every model, no supports needed; overhangs <= 45°.
- Shelving and wall-like pieces export lying on their backs (`lay_on_back`).
- Sliding/peg fits: `FIT_CLEARANCE` 0.2 mm per side (unscaled).
- Debossed text: >= 0.4 mm stroke, 0.3 mm deep; omitted if it won't fit.
- Legs at small scales become solid plinths/skirts.

## Catalog
Current: 210 models (residential 44, kitchen & bath 13, people & entourage 53,
decor 19, school 17, arena 12, gym 13, pool & patio 12, office/industrial 27). The v1 list below was the
starting point; see the README for everything.

### v1
**Residential:** beds (twin, twin XL, full, queen, king, cal king), nightstand,
dresser, sofa (2- and 3-seat), sectional, armchair, coffee table, dining table
(4/6/8), dining chair, desk, office chair, bookcase, TV stand, wardrobe.

**Kitchen & bath:** toilet, bathroom sink/vanity, bathtub, shower stall,
base/upper cabinets, kitchen island, fridge, range/stove, dishwasher, kitchen sink.

**People & entourage:** standing, walking, sitting, child, wheelchair user,
car, deciduous tree, conifer, potted plant.

**Office / commercial / industrial:** office desk, conference table, cubicle
partition, filing cabinet, pallet rack, pallet, workbench, forklift.

## Repo layout
Each model gets its own folder holding everything for it:
```
lib/                              shared modules: scale(), min-feature clamp, bed label, detail switch;
                                  people.scad + people_p1/p2/p3.scad (poses), dog.scad
models/<category>/<item>/
  <item>.scad                     parametric source (real-world inches)
  <item>_1-200.stl                abstract
  <item>_1-100.stl                abstract
  <item>_1-50.stl                 detailed
  preview.png                     1:50 detailed render (README grid)
  preview_small.png               1:200 render (used for small-scale examples)
scripts/build.sh                  exports STLs + PNGs, regenerates README below <!-- GENERATED -->
scripts/check.py                  printability check (watertight, one body, flat bottom, overhangs)
scripts/scenes.py                 renders docs/scenes/*.png (mix & match shelves)
docs/scenes/seated_*.png          static seated-fit renders (not made by scenes.py)
docs/EXTERNAL_MODELS.md           links-only list of other people's STLs
README.md
CLAUDE.md
```

## Build steps
1. `lib/` core: unit conversion, `SCALE`, `NOZZLE`, `min_feature()`, `DETAIL`
   auto-set from scale, bed label module.
2. Models, category by category, each exposing a `model()` at real-world size.
3. `scripts/build.sh`: OpenSCAD CLI loop -> STLs per scale + PNG renders.
4. README grid: one section per category, one HTML table cell per model with
   `preview.png` and the name below linking to the model folder. A separate
   section shows a handful of 1:200 renders as small-scale examples.
5. Check STLs with `scripts/check.py` and commit.
