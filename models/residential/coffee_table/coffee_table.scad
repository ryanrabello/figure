include <../../../lib/figure.scad>
// @name: Coffee Table

// 48 x 24 x 18 waterfall coffee table: solid end panels, a floor-level
// lower shelf and 45° brackets under the top to shorten its bridge.
W = 48;  D = 24;  H = 18;
TOP_T = mf(1.5);
END_T = mf(2);
SHELF_T = mf(1.5);
SHELF_IN = 1.5;           // shelf inset from front and back
BR = 5;                   // 45° bracket size under the top

module model() {
    // End panels.
    for (x = [0, W - END_T]) translate([x, 0, 0]) cbox([END_T, D, H]);
    // Top.
    translate([0, 0, H - TOP_T]) cbox([W, D, TOP_T]);
    // Lower shelf on the floor between the ends.
    translate([END_T - 0.5, SHELF_IN, 0]) cbox([W - 2 * END_T + 1, D - 2 * SHELF_IN, SHELF_T]);
    // 45° brackets inside each end, under the top.
    zt = H - TOP_T + 0.01;
    for (s = [0, 1])
        translate([s ? W - END_T + 0.01 : END_T - 0.01, 1, 0])
        mirror([s, 0, 0])
        rotate([90, 0, 0]) mirror([0, 0, 1]) linear_extrude(D - 2)
            polygon([[0, zt], [BR, zt], [0, zt - BR]]);
}

figure() model();
