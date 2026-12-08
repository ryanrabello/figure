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
- People are stylized faceless silhouettes.
- No multi-item print plates; individual STLs only.

## Layout
- `lib/` shared modules, `models/<category>/<item>.scad`
- `stl/<scale>/<category>/<item>.stl` (committed), `images/<item>.png`
- `scripts/build.sh` regenerates STLs, PNG screenshots and the README table.

## Workflow
- After adding/changing a model, run `scripts/build.sh` and commit sources,
  STLs, images and the updated README together.
- Commit directly to `main` (owner's preference).
