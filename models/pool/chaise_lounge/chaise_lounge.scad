include <../../../lib/figure.scad>
// @name: Chaise Lounge

// Pool chaise lounge, 78 x 26 in: a flat seat 13 in high and a backrest
// reclined about 40° at the head end (+x). Two solid side panels form the
// base; between them the seat bridges a short opening (about 22 in).
// Slats are shallow grooves across the seat and back.
L = 78;  W = 26;
SZ = 13;                     // seat top
HINGE = 50;                  // where the back starts (x)
BACK_A = 40;                 // back recline from horizontal
BACK_TOP = SZ + (L - HINGE) * tan(BACK_A);
PANEL = mf(2);               // side panel thickness
SLAB = 3;                    // seat/back slab thickness

module profile() {
    polygon([[0, 0], [L, 0], [L, BACK_TOP], [HINGE, SZ], [0, SZ]]);
}
// Extrude a (x, z) profile across y from y0, thickness t, chamfered sides.
module cplate(t, y0 = 0, k = 0.4) {
    kk = min(k, t / 3);
    hull() {
        translate([0, y0 + kk, 0]) rotate([90, 0, 0]) mirror([0, 0, 1]) linear_extrude(t - 2 * kk) children();
        translate([0, y0, 0]) rotate([90, 0, 0]) mirror([0, 0, 1]) linear_extrude(t) offset(delta = -kk) children();
    }
}

module model() {
    k = CHAMFER_MM / IN;
    difference() {
        // body: the full side profile across the width; the profile is not
        // convex, so the seat part and the back part are chamfered separately
        union() {
            cplate(W, 0, k) polygon([[0, 0], [HINGE + 1, 0], [HINGE + 1, SZ], [0, SZ]]);
            cplate(W, 0, k) polygon([[HINGE - 1, 0], [L, 0], [L, BACK_TOP], [HINGE - 1, SZ - tan(BACK_A)]]);
        }
        // open base between the side panels, under the seat (flat bridge)
        if (DETAILED) translate([4, PANEL, -1]) cube([HINGE - 8, W - 2 * PANEL, SZ - SLAB + 1]);
        if (DETAILED) {
            g = mg(1);  d = mm2in(0.35);
            // seat slats: grooves across the width
            for (x = [3 : 3.5 : HINGE - 2])
                translate([x, 1.5, SZ - d]) cube([g, W - 3, 1]);
            // back slats, following the recline
            for (s = [3 : 3.5 : (L - HINGE) / cos(BACK_A) - 2])
                translate([HINGE, 1.5, SZ]) rotate([0, -BACK_A, 0])
                    translate([s, 0, -d]) cube([g, W - 3, 1]);
            // side panel recess (frame look) on both faces
            for (y = [-1 + d, W - d]) translate([6, y, 3]) cube([HINGE - 12, 1, SZ - 6]);
            // and a matching triangular recess under the back
            for (y = [-1 + d, W - d]) translate([0, y + 1, 0]) rotate([90, 0, 0])
                linear_extrude(1) polygon([[HINGE + 2, 3], [L - 4, 3],
                    [L - 4, SZ - 3 + (L - 4 - HINGE - 2) * tan(BACK_A) - 3]]);
        }
    }
    // headrest pillow at the top of the back
    if (DETAILED) {
        ps = 9;  pt = 2;
        translate([L - (ps + 0.5) * cos(BACK_A) + 0.5 * sin(BACK_A), 3, BACK_TOP - (ps + 0.5) * sin(BACK_A) - 0.5 * cos(BACK_A)])
            rotate([0, -BACK_A, 0]) cbox([ps, W - 6, pt + 0.5], c = 0.8, bottom = false);
    }
}

figure() model();
