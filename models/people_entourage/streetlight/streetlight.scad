include <../../../lib/figure.scad>
// @name: Streetlight

// Street light, about 20 ft tall: a tapered pole on a cast base, a straight
// arm rising at 45° and a wedge-shaped (cobra) lamp head. Real-world inches.
// The pole stands on a thin round base plate (like the tree kits). The arm
// is exactly 45°, and the lamp head is an inverted frustum whose underside
// is 45° on every side, so nothing overhangs.

BASE_T = mm2in(1.6);                 // base plate thickness
BASE_D = max(36, mm2in(14));         // base plate diameter
POLE_D0 = mf(8);                     // pole diameter at the bottom
POLE_D1 = mf(5);                     // ... at the top
POLE_H  = 228;                       // pole top (19 ft)
ARM_Z   = 200;                       // arm springs from the pole here
ARM_RUN = 44;                        // arm reach (and rise, at 45°)
A       = mf(3);                     // arm section
HEAD_L  = 24;  HEAD_W = 11;  HEAD_T = 2.5;

module pole() {
    translate([0, 0, BASE_T - 0.01])
        cylinder(h = POLE_H - BASE_T, d1 = POLE_D0, d2 = POLE_D1);
    // cast base collar with a 45° shoulder
    if (DETAILED) translate([0, 0, BASE_T - 0.01]) {
        cylinder(h = 20, d = 12);
        translate([0, 0, 20 - 0.01]) cylinder(h = (12 - POLE_D0) / 2 + 0.01, d1 = 12, d2 = POLE_D0);
    }
    // cap: a short 45° cone on the top
    translate([0, 0, POLE_H - 0.01]) cylinder(h = POLE_D1 / 2, d1 = POLE_D1, d2 = 0.5);
}

// Arm: hull of two cubes offset 45° up and out, so its underside is 45°.
module arm() {
    hull() {
        translate([-A / 2, -A / 2, ARM_Z]) cube([A, A, A]);
        translate([ARM_RUN - A / 2, -A / 2, ARM_Z + ARM_RUN]) cube([A, A, A]);
    }
}

// Lamp head: hull of the top slab and a small foot on the arm end; the
// sides drop at 45° from the slab to the foot.
module head() {
    fx = A;                                       // foot length
    drop = max((HEAD_L - fx) / 2, (HEAD_W - A) / 2);
    cx = ARM_RUN;                                 // head centre, over the arm end
    z0 = ARM_Z + ARM_RUN + 0.5;                   // foot level (inside the arm end)
    hull() {
        translate([cx - fx / 2, -A / 2, z0]) cube([fx, A, 0.01]);
        translate([cx - HEAD_L / 2, -HEAD_W / 2, z0 + drop])
            cbox([HEAD_L, HEAD_W, HEAD_T], bottom = false);
    }
}

module model() {
    ccyl(h = BASE_T, d = BASE_D, bottom = false);
    pole();
    arm();
    head();
}

figure() model();
