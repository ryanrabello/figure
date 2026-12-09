include <../../../lib/figure.scad>
// @name: Low Cover Wall

// Waist-high cover wall, 96 long x 12 deep x 40 high: a precast-style
// wall on a slightly wider plinth, with a cap that overhangs 1 in each side
// on a 45° underside, and V-groove panel joints every 24 in on both faces.
L = 96;  D = 12;  H = 40;
CAP = 4;        // cap height
OV  = 1;        // cap overhang per side
PL  = 3;        // plinth height
PO  = 0.8;      // plinth proud per side

module vgroove_z(x, y, z0, z1) translate([x, y, (z0 + z1) / 2]) rotate(45)
    cube([1.1, 1.1, z1 - z0], center = true);

module model() {
    difference() {
        union() {
            // plinth (45° top bevel so it reads as a step)
            translate([0, -PO, 0]) cbox([L, D + 2 * PO, PL], bottom = false);
            // body
            cbox([L, D, H - CAP + 0.5], bottom = false);
            // cap with 45° underside
            hull() {
                translate([0, 0, H - CAP - OV]) cbox([L, D, 0.01 + OV], bottom = false);
                translate([0, -OV, H - CAP]) cbox([L, D + 2 * OV, CAP]);
            }
        }
        if (DETAILED) {
            for (i = [1 : L / 24 - 1], y = [0, D])
                vgroove_z(i * 24, y, PL, H - CAP - OV);
            // cap joints
            for (i = [1 : L / 24 - 1]) translate([i * 24, D / 2, H])
                rotate([0, 45, 0]) cube([1.1, D + 2 * OV + 2, 1.1], center = true);
            // small drain slot at the base line, 45° roof
            for (x = [12, L - 12]) translate([x, -PO - 1, 0])
                rotate([-90, 0, 0]) linear_extrude(D + 2 * PO + 2)
                    polygon([[-1.8, 0.5], [-1.8, -0.8], [0, -2.6], [1.8, -0.8], [1.8, 0.5]]);
        }
    }
}

figure() model();
