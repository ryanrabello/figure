include <../../../lib/figure.scad>
// @name: Crib

// Standard crib: 28 x 52 mattress, solid head and foot panels, slatted
// long sides (slats >= 0.8 mm, gaps >= 0.4 mm at 1:50; real gaps under the
// 2 3/8 in safety limit). Solid sides at 1:100 / 1:200.
MAT_W = 28;  MAT_L = 52;  MAT_H = 6;
SIDE_T = mf(1.6);           // slat / rail thickness (x)
END_T  = mf(2);             // head and foot panel thickness (y)
W = MAT_W + 2 * SIDE_T;
L = MAT_L + 2 * END_T;
BASE_H = 14;                // solid base under the mattress
RAIL_Z = 35;                // top of the side rails
HEAD_H = 42;  FOOT_H = 38;
RAIL_H = 2;
SLAT_W = mf(1.6);           // slat width along y

module model() {
    // Head (high y) and foot panels.
    cbox([W, END_T, FOOT_H], c = DETAILED ? 1 : undef);
    translate([0, L - END_T, 0]) cbox([W, END_T, HEAD_H], c = DETAILED ? 1 : undef);
    // Solid base and mattress.
    translate([0, END_T - 0.5, 0]) cbox([W, MAT_L + 1, BASE_H]);
    translate([SIDE_T, END_T, BASE_H - 0.5]) cbox([MAT_W, MAT_L, MAT_H + 0.5], c = DETAILED ? 1.2 : undef);
    // Long sides.
    for (x = [0, W - SIDE_T]) translate([x, END_T - 0.5, 0]) {
        if (!DETAILED) cbox([SIDE_T, MAT_L + 1, RAIL_Z]);
        else {
            translate([0, 0, RAIL_Z - RAIL_H]) cbox([SIDE_T, MAT_L + 1, RAIL_H]);
            n = floor((MAT_L - 2.4) / (SLAT_W + 2.4));
            g = (MAT_L - n * SLAT_W) / (n + 1);
            for (i = [0 : n - 1])
                translate([0, 0.5 + g + i * (SLAT_W + g), BASE_H - 1])
                    cbox([SIDE_T, SLAT_W, RAIL_Z - BASE_H + 0.5], bottom = false);
        }
    }
}

figure() model();
