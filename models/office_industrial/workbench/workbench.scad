include <../../../lib/figure.scad>
// @name: Workbench

// Workbench 72 x 30 x 36: thick top on two panel legs, a lower shelf, a
// drawer and a pegboard back panel with a few hanging tools. Front at y = 0.
// Printed lying on its back (pegboard on the bed): top, shelf and legs all
// become vertical walls, so nothing bridges.
W = 72;  D = 30;  H = 36;
T  = mf(1.75);      // top thickness
PL = mf(2);         // panel leg thickness
ST = mf(1.25);      // shelf thickness
PB = mf(1);         // pegboard thickness
PH = 36;            // pegboard height above the top
G  = mg(0.8);
HD = mf(1);

// Areas covered by tools [x, z, w, h]: no pegboard holes there (they would
// become sealed voids).
TOOL_AREAS = [[7.5, H + 9, 7, 15], [19, H + 11, 10, 12], [32, H + 8, 17, 9], [51, H + 13, 16, 4]];
function under_tool(x, z) =
    len([for (r = TOOL_AREAS) if (x > r[0] - 1 && x < r[0] + r[2] + 1 && z > r[1] - 1 && z < r[1] + r[3] + 1) 1]) > 0;

module tools() {
    rz = 0.7;   // relief
    y = D - PB - rz;
    // hammer
    translate([10, y, H + 10]) cbox([mf(1.4), rz + 1, 12]);
    translate([7.5, y, H + 21]) cbox([6.5, rz + 1, mf(1.8)]);
    // wrenches
    for (i = [0 : 2]) translate([20 + i * 3.5, y, H + 12 + i]) cbox([mf(1.4), rz + 1, 10 - 2*i]);
    // hand saw
    translate([36, y, H + 10]) hull() {
        cube([12, rz + 1, 0.1]);
        translate([0, 0, 5]) cube([2, rz + 1, 0.1]);
    }
    translate([33, y, H + 9]) cbox([4, rz + 1, 7]);
    // shelf bracket strip
    translate([52, y - 4, H + 14]) cbox([14, 4.5 + rz, mf(1.2)]);
}

module model() lay_on_back(D) {
    // top
    translate([0, 0, H - T]) cbox([W, D, T]);
    // panel legs (flush with the back)
    for (x = [2, W - 2 - PL]) translate([x, 2, 0]) cbox([PL, D - 2, H - T + 0.5], bottom = false);
    // lower shelf
    translate([2 + PL - 0.5, 4, 6]) cbox([W - 4 - 2*PL + 1, D - 4, ST]);
    // pegboard
    translate([0, D - PB, H - 0.5]) difference() {
        cbox([W, PB, PH + 0.5]);
        if (DETAILED) for (x = [3 : 3 : W - 2], z = [3.5 : 3 : PH - 1])
            if (!under_tool(x, H - 0.5 + z)) translate([x, -0.01, z]) rotate([-90, 0, 0]) cylinder(h = 0.6, d = mg(0.9), $fn = 8);
    }
    if (DETAILED) {
        tools();
        // drawer under the top, right side
        dx = W - 2 - PL - 22;
        translate([dx, 1, H - T - 6]) cbox([22, D - 1, 6.5]);
        translate([dx + 8, 1 - HD, H - T - 3.5]) cbox([6, HD + 0.5, mf(1)]);
    }
}

figure() model();
