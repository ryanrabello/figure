include <../../../lib/figure.scad>
// @name: Fridge

// French-door refrigerator, real-world inches.
// x = width (36), y = depth (30, front face at y = 0), z = height (70).
W = 36;
D = 30;
H = 70;
SPLIT = 28;         // freezer drawer / fresh-food door split height
G  = mg(0.9);       // groove width (>= 0.4 mm printed)
GD = 1.0;           // groove depth
HD = mf(1.8);       // handle standoff from the door face

// Horizontal V-groove across the front at height z: 45 degree faces, no bridging.
module hgroove(z) {
    s = max(G, GD) * sqrt(2);
    translate([-1, 0, z]) rotate([0, 90, 0]) rotate([0, 0, 45])
        translate([-s / 2, -s / 2, 0]) cube([s, s, W + 2]);
}

// Vertical groove from z0 to z1 at x.
module vgroove(x, z0, z1) {
    translate([x - G / 2, -1, z0]) cube([G, GD + 1, z1 - z0]);
}

// Handle bar on the front face; its underside slopes at 45 degrees back to
// the face so it prints without supports.
module handle(x, z, w, h) {
    hull() {
        translate([x, -HD, z]) cbox([w, HD + 0.5, h]);
        translate([x, -0.01, z - HD]) cube([w, 0.5, h + HD]);
    }
}

module model() {
    if (DETAILED) {
        difference() {
            cbox([W, D, H]);
            hgroove(SPLIT);
            vgroove(W / 2, SPLIT, H + 1);
            // Toe grille: shallow V-groove near the floor.
            hgroove(3);
        }
        // Fresh-food door handles, either side of the centre split.
        handle(W / 2 - 3.5, SPLIT + 10, mf(1.4), 26);
        handle(W / 2 + 3.5 - mf(1.4), SPLIT + 10, mf(1.4), 26);
        // Freezer drawer handle across the top of the drawer.
        handle(6, SPLIT - 6, W - 12, mf(1.4));
    } else {
        cbox([W, D, H]);
    }
}

figure() model();
