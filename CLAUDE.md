# CLAUDE.md

Architectural model furniture/figures in OpenSCAD, exported as FDM-printable STLs.
Full design decisions live in `PLAN.md`; read it before adding models.

## Key rules
- Model at real-world size in inches (US standards); `lib/` handles scaling to mm.
- Scales: 1:200, 1:100, 1:50 (imperial 1:192/1:96/1:48 may be added later).
- Printer: FDM, 0.4 mm nozzle. Min feature 0.8 mm, min gap 0.4 mm, flat bottoms,
  no supports, overhangs <= 45°.
- Detail is scale-driven: abstract at 1:200/1:100, detailed at 1:50.
- Only beds get debossed underside labels (TWIN, TWIN XL, FULL, QUEEN, KING,
  CAL KING; short codes T/TXL/F/Q/K/CK when space is tight).
- People are stylized faceless silhouettes. Print upright on a base disc. People (only) may need tree supports when a pose requires it (seated, wheelchair); prefer support-free, and mark ones that need supports with a `// @supports: tree` line, which the README shows as "(supports)".
- No multi-item print plates; individual STLs only.
- Every edge is chamfered with lib's `cbox()`/`ccyl()`, so nothing is pointy.
- Shelving is modular, like a toy. Shelves (bookcase, pallet rack) are printed
  empty, and books, decor and pallet loads are separate models. They fit
  together through the fit constants in `lib/figure.scad` (SHELF_*, RACK_*,
  PALLET_*). Keep those clear openings exact.
- Print orientation: export STLs print-ready. Use `lay_on_back(d)` for shelving
  (shelves face up). Previews render upright via `-D PREVIEW=true`.
- Kits: a `// @parts: trunk tier1 ...` line exports one STL per part (`-D PART=...`); `PART="all"` is the assembled preview. Sliding fits use `FIT_CLEARANCE` (0.2 mm per side, unscaled).
- A `// @name:` line sets the README name. A `// @scales: 50` line limits which
  scales are exported (small accessories are 1:50 only).
- Validate with `python3 scripts/check.py`: watertight, one body, flat bottom.

## Layout
- `lib/` shared modules.
- One folder per model: `models/<category>/<item>/` holds `<item>.scad`,
  `<item>_1-200.stl`, `<item>_1-100.stl`, `<item>_1-50.stl` (committed),
  `preview.png` (1:50 detailed) and `preview_small.png` (1:200).
- `scripts/build.sh` regenerates STLs, previews and the README grid.
- Categories: residential, kitchen_bath, people_entourage, decor, school, arena, office_industrial. Arena props are ORIGINAL designs, never replicas of any game's assets.
- README: image grid grouped by category (HTML table, image + name in one cell,
  name links to the model folder), showing 1:50 previews only, plus a short
  "small-scale examples" section of 1:200 previews.

## Workflow
- After adding/changing a model, run `scripts/build.sh` and commit sources,
  STLs, images and the updated README together.
- Commit directly to `main` (owner's preference).
