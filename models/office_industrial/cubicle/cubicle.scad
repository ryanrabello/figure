include <../../../lib/figure.scad>
// @name: Cubicle Workstation

// 6 x 6 ft workstation: back and two side partition panels (2 thick, 54
// tall), an L-shaped work surface (back run + left return), a file
// pedestal and an overhead binder bin. Open side at y = 0.
// Printed lying on its back (back panel on the bed): the panels and work
// surfaces all become vertical walls, so nothing bridges.
W  = 72;  D = 72;
PT = mf(2);         // panel thickness
PH = 54;            // panel height
WS = 29;            // work surface top
WT = mf(1.25);      // work surface thickness
BD = 30;            // back run depth
RD = 24;            // return depth
G  = mg(0.8);  GD = 0.6;

module panels() {
    // back panel (inner face at y = D - PT)
    translate([0, D - PT, 0]) difference() {
        cbox([W, PT, PH], bottom = false);
        if (DETAILED) for (z = [WS + 1.5, 42]) translate([-1, -GD, z - G/2]) cube([W + 2, 2 * GD, G]);
    }
    // side panels
    for (x = [0, W - PT]) translate([x, 0, 0]) difference() {
        cbox([PT, D, PH], bottom = false);
        if (DETAILED) for (z = [WS + 1.5, 42], xi = [x == 0 ? PT - GD : -GD])
            translate([xi, -1, z - G/2]) cube([2 * GD, D + 2, G]);
    }
    if (DETAILED) {
        // top caps and base trim
        translate([-0.4, D - PT - 0.4, PH - 1.5]) cbox([W + 0.8, PT + 0.4, 1.5]);
        for (x = [0, W - PT]) translate([x - 0.4, -0.4, PH - 1.5]) cbox([PT + 0.8, D + 0.4, 1.5]);
    }
}

module surfaces() {
    y0 = D - PT - BD;
    translate([PT - 0.5, y0, WS - WT]) cbox([W - 2*PT + 1, BD + 0.5, WT]);            // back run
    translate([PT - 0.5, 4, WS - WT]) cbox([RD + 0.5, y0 - 4 + 1, WT]);                // return
    // file pedestal under the right end of the back run
    pw = 15;  px = W - PT - pw - 1;
    translate([px, D - PT - 24, 0]) difference() {
        cbox([pw, 24 + 0.5, WS - WT - 1]);
        if (DETAILED) for (z = [10, 17, 22]) translate([-1, -1, z - G/2]) cube([pw + 2, 1 + GD, G]);
    }
    translate([px, D - PT - 1, WS - WT - 1.5]) cube([pw, 1.5, 2]);  // ties the pedestal to the back panel
    // overhead binder bin on the back panel
    if (DETAILED) translate([PT + 8, D - PT - 14, 40]) difference() {
        cbox([W - 2*PT - 16, 14.5, 14]);
        translate([2, -1, 3]) cube([W - 2*PT - 20, 1 + GD, 8]);   // flipper door recess
    }
}

module model() lay_on_back(D) {
    panels();
    surfaces();
}

figure() model();
