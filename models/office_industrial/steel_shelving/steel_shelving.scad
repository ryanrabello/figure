include <../../../lib/figure.scad>
// @name: Wire Shelving

// Wire / steel shelving unit, 48 x 24 x 72, five shelves on four corner
// posts. At 1:50 the shelves are open wire grids (front-to-back wires in a
// frame). Front at y = 0.
// Printed lying on its back: the shelves become vertical walls and their
// wires vertical ribs; the front posts bridge short spans between shelves.
W = 48;  D = 24;  H = 72;
P  = mf(1.25);              // post section
ST = mf(1.2);               // shelf thickness
FR = mf(1.2);               // shelf frame width
WIRE = mf(0.9);  GAP = mg(0.9);
SZ = [5, 21.5, 38, 54.5, H - ST];   // shelf bottoms

module shelf(z) translate([0, 0, z]) difference() {
    cbox([W, D, ST]);
    if (DETAILED) {
        n = floor((W - 2*FR - P + GAP) / (WIRE + GAP));
        x0 = (W - (n * (WIRE + GAP) - WIRE)) / 2;
        for (i = [0 : n - 2]) translate([x0 + WIRE + i * (WIRE + GAP), FR, -1])
            cube([GAP, D - 2*FR, ST + 2]);
    }
}

module model() lay_on_back(D) {
    for (x = [0, W - P], y = [0, D - P]) translate([x, y, 0]) cbox([P, P, H], bottom = false);
    for (z = SZ) shelf(z);
    // bottom side ties between front and back posts
    for (x = [0, W - P]) translate([x, 0, 0]) cbox([P, D, mf(1.5)], bottom = false);
}

figure() model();
