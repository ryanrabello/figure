# CLAUDE.md

Architectural model furniture/figures in OpenSCAD, exported as FDM-printable STLs.
Full design decisions live in `PLAN.md`; read it before adding models.

## Key rules
- Model at real-world size in inches (US standards); `lib/` handles scaling to mm.
- Scales: 1:200, 1:100, 1:50 (imperial 1:192/1:96/1:48 may be added later).
  1:50 is the primary built scale for now: every model has a 1:50 STL; people
  and tree kits also have 1:100, and 8 README examples have 1:200. Build
  other scales on demand (`SCALES="200" ./scripts/build.sh models/<cat>/<item>`).
- Printer: FDM, 0.4 mm nozzle. Min feature 0.8 mm, min gap 0.4 mm, flat bottoms,
  no supports, overhangs <= 45°.
- Detail is scale-driven: abstract at 1:200/1:100, detailed at 1:50.
- Only beds get debossed underside labels (TWIN, TWIN XL, FULL, QUEEN, KING,
  CAL KING; short codes T/TXL/F/Q/K/CK when space is tight).
- People are stylized faceless silhouettes. Print upright on a base disc. All
  current poses (incl. sitting, wheelchair) print support-free. People (only)
  may use tree supports if a future pose truly needs them; mark those with a
  `// @supports: tree` line, which the README shows as "(supports)". Pose code
  lives in `lib/people.scad` plus `lib/people_p1/p2/p3.scad`; dogs in `lib/dog.scad`.
- Seated/lying poses match the seat heights of the actual furniture models
  (toilet, chairs, sofa, bed edge, bar stool). Swimmers and floats are cut flat
  at the waterline to sit on the pools' water.
- No multi-item print plates; individual STLs only.
- Every edge is chamfered with lib's `cbox()`/`ccyl()`, so nothing is pointy.
- Shelving is modular, like a toy. Shelves (bookcase, pallet rack) are printed
  empty, and books, decor and pallet loads are separate models. They fit
  together through the fit constants in `lib/figure.scad` (SHELF_*, RACK_*,
  PALLET_*). Keep those clear openings exact.
- Print orientation: export STLs print-ready. Use `lay_on_back(d)` for shelving
  (shelves face up). Previews render upright via `-D PREVIEW=true`.
- Kits: a `// @parts: trunk tier1 ...` line exports one STL per part
  (`<item>_<part>_1-<s>.stl`, via `-D PART=...`); `PART="all"` is the assembled
  preview. Sliding/peg fits use `FIT_CLEARANCE` (0.2 mm per side, unscaled).
  Examples: tree kits (tiers/puffs on a trunk post); arena grid tile + peg wall.
- A `// @name:` line sets the README name. A `// @scales: 50` line limits which
  scales are exported (small accessories are 1:50 only).
- Directives are comment lines in the .scad: `@name`, `@scales`, `@parts`, `@supports`.
- Validate with `python3 scripts/check.py [stl...]`: watertight, one body, flat
  bottom, overhang area.

## Layout
- `lib/` shared modules.
- One folder per model: `models/<category>/<item>/` holds `<item>.scad`,
  `<item>_1-200.stl`, `<item>_1-100.stl`, `<item>_1-50.stl` (committed),
  `preview.png` (1:50 detailed) and `preview_small.png` (1:200).
- `scripts/build.sh` regenerates STLs, previews and the README (everything below
  `<!-- GENERATED -->`; the intro above it is hand-written, incl. model counts).
- `scripts/scenes.py` renders the "Mix & match" shelf scenes to `docs/scenes/`
  (delete `.scene_cache/` first if shelving/decor/pallet models changed).
  `docs/scenes/seated_*.png` are static seated-fit renders (not from scenes.py;
  keep them); build.sh shows them under "Seated figures on real furniture".
- `docs/EXTERNAL_MODELS.md`: links-only list of other people's STLs.
- Categories: residential, kitchen_bath, people_entourage, decor, school, arena, gym, pool,
  office_industrial (titles/order in build.sh's `CATS`). Arena props are ORIGINAL designs, never replicas of any game's assets.
- README: image grid grouped by category (HTML table, image + name in one cell,
  name links to the model folder), showing 1:50 previews only, plus a short
  "small-scale examples" section of 1:200 previews (up to 8, round-robin by category).

## Workflow
- After adding/changing a model, run `SCALES="50" ./scripts/build.sh models/<cat>/<item>`
  (also regenerates the README), update the intro counts, and commit sources,
  STLs, images and the updated README together.
- Commit directly to `main` (owner's preference).
