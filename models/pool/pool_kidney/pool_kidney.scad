include <../../../lib/figure.scad>
// @name: Kidney Pool

// Kidney-shaped in-ground pool, about 14 x 28 ft, shown as a slab like the
// rectangular pool: a 3 ft free-form deck follows the pool outline around a
// flat water surface recessed 6 in below the coping top. Arc-shaped entry
// steps fill the small (shallow) lobe. Overall about 20 x 34 ft.
DECK = 36;
WZ = max(3, mm2in(1.2));      // water surface height (slab under the water)
REC = max(6, mm2in(0.8));     // water below the coping top
TOP = WZ + REC;
K = CHAMFER_MM / IN;          // edge chamfer
SL = [70, 270];  SR = 66;     // small (shallow) lobe
BL = [84, 84];   BR = 84;     // big (deep) lobe

module kidney2d(o = 0) {
    offset(r = o)
    offset(r = 14) offset(r = -14)        // round the notch corners
    difference() {
        hull() {
            translate(BL) circle(r = BR, $fn = 96);
            translate(SL) circle(r = SR, $fn = 96);
        }
        translate([200, 178]) circle(r = 66, $fn = 96);   // the kidney notch
    }
}

// Extrude a 2D shape to height h with a 45° chamfered top edge (stepped).
module cext(h, k, o = 0) {
    n = 3;
    linear_extrude(h - k) kidney2d(o);
    for (i = [1:n]) translate([0, 0, h - k + (i - 1) * k / n])
        linear_extrude(k / n) kidney2d(o - k * i / n);
}

module model() {
    difference() {
        translate([DECK, DECK, 0]) cext(TOP, K, DECK);
        // water recess; its coping edge is chamfered by the stepped flare
        translate([DECK, DECK, WZ]) {
            linear_extrude(REC + 1) kidney2d();
            for (i = [1:3]) translate([0, 0, REC - K * i / 3])
                linear_extrude(REC) kidney2d(K * (4 - i) / 3 - K / 3);
        }
        if (DETAILED) {
            g = mg(1);  d = mm2in(0.3);
            // coping band: groove 12 in out from the water's edge
            translate([DECK, DECK, TOP - d]) linear_extrude(1)
                difference() { kidney2d(12 + g); kidney2d(12); }
        }
    }
    // arc entry steps in the shallow lobe
    if (DETAILED) translate([DECK, DECK, 0]) intersection() {
        translate([0, 0, WZ - 0.01]) linear_extrude(REC) kidney2d();
        for (i = [1:3])
            translate([SL[0], SL[1] + SR, 0])
                cylinder(r = 16 * (4 - i) + 8, h = WZ + REC * (1 - i / 4), $fn = 64);
    }
}

figure() model();
