include <../../../lib/figure.scad>
// @name: Lockers

// Bank of four full-height lockers (each 12 wide, 18 deep, 72 tall), front
// at y = 0. Doors are outlined by grooves and carry vent slots top and
// bottom, a number plate and a latch handle.
N  = 4;
LW = 12;  D = 18;  H = 72;
W  = N * LW;
BASE = 4;                   // recessed base
G  = mg(0.8);  GD = 0.7;
HD = mf(1);

module model() {
    if (DETAILED) {
        difference() {
            cbox([W, D, H]);
            // base recess, 45° top
            hull() {
                translate([-1, -1, -1]) cube([W + 2, 2.5, BASE + 1]);
                translate([-1, -1, -1]) cube([W + 2, 1.01, BASE + 2.5]);
            }
            // door outline: horizontal grooves top and bottom, verticals between
            for (z = [BASE + 1, H - 2]) translate([0.8, -1, z - G/2]) cube([W - 1.6, 1 + GD, G]);
            for (i = [0 : N]) translate([min(max(i * LW, 0.8), W - 0.8) - G/2, -1, BASE + 1])
                cube([G, 1 + GD, H - 3 - BASE]);
            for (i = [0 : N - 1]) {
                x0 = i * LW;
                // vent slots
                for (z = [H - 6, H - 8, H - 10, BASE + 4, BASE + 6, BASE + 8])
                    translate([x0 + 3, -1, z - G/2]) cube([LW - 6, 1 + GD, G]);
                // number plate
                translate([x0 + LW/2 - 1.5, -1, H - 14.5]) cube([3, 1 + 0.4, 2]);
            }
        }
        // latch handles
        for (i = [0 : N - 1]) translate([i * LW + LW - 3.2, -HD, 34]) cbox([mf(1.2), HD + 0.5, 6]);
    } else {
        cbox([W, D, H]);
    }
}

figure() model();
