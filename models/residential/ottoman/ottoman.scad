include <../../../lib/figure.scad>
// @name: Ottoman

// 30 x 20 x 18 upholstered ottoman on a recessed plinth, with a cushion top
// and button tufting at 1:50.
W = 30;  D = 20;  H = 18;
PL_H = 4;  PL_R = 1.5;     // plinth height and recess
TOP_H = 4;                 // cushion top

module model() {
    translate([PL_R, PL_R, 0]) cbox([W - 2 * PL_R, D - 2 * PL_R, PL_H + 1]);
    if (!DETAILED) translate([0, 0, PL_H]) cbox([W, D, H - PL_H]);
    else difference() {
        union() {
            translate([0, 0, PL_H]) cbox([W, D, H - PL_H - TOP_H + 0.5], c = 1.2);
            translate([0.3, 0.3, H - TOP_H]) cbox([W - 0.6, D - 0.6, TOP_H], c = 1.5);
        }
        // Button tufts: 3 x 2 dimples in the top.
        for (i = [1 : 3], j = [1 : 2])
            translate([i * W / 4, j * D / 3, H - 0.8]) cylinder(h = 1, d = mf(1.6));
    }
}

figure() model();
