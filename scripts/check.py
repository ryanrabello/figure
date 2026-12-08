#!/usr/bin/env python3
"""Printability check for exported STLs (needs `pip install trimesh scipy networkx`).

    python3 scripts/check.py                 # every *_1-*.stl under models/
    python3 scripts/check.py path/to.stl ...

Per file, it reports:
- watertight: the mesh is closed and manifold.
- bodies: the number of separate solids (must be 1).
- z0: the lowest point (must be 0).
- base: footprint area touching the bed, in mm^2.
- size: the bounding box, in mm.
- overhang: area of downward faces steeper than 45° that are above the bed, in
  mm^2. Bridges and debossed label ceilings also count here, so check that this is one of those or ~0.
"""
import glob, sys
import numpy as np
import trimesh

files = sys.argv[1:] or sorted(glob.glob("models/*/*/*_1-*.stl"))
bad = 0
for f in files:
    m = trimesh.load(f)
    zmin = m.bounds[0][2]
    n, c, a = m.face_normals, m.triangles_center, m.area_faces
    on_bed = (n[:, 2] < -0.99) & (c[:, 2] < zmin + 0.01)
    over = (n[:, 2] < -np.cos(np.radians(45)) - 1e-3) & ~on_bed
    bodies = len(m.split(only_watertight=False))
    ok = m.is_watertight and bodies == 1 and abs(zmin) < 1e-3 and a[on_bed].sum() > 1
    bad += not ok
    print(f"{'OK  ' if ok else 'FAIL'} {f}\n     watertight={m.is_watertight} bodies={bodies} "
          f"z0={zmin:.3f} base={a[on_bed].sum():.1f} size={np.round(m.extents, 1).tolist()} "
          f"overhang={a[over].sum():.1f}")
sys.exit(1 if bad else 0)
