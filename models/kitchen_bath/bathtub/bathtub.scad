include <../../../lib/figure.scad>
// @name: Bathtub

// 60 x 30 in alcove bathtub, real-world inches.
// x = length (60), y = width (30, y = 30 is the back wall), z = height (17).
L = 60;
W = 30;
H = 17;
RIM  = mf(3.5);   // side / front rim width (>= 0.8 mm printed)
DECK = 6;         // wider deck at the faucet end (x = 0)
FLOOR = 2.5;      // basin floor thickness

module basin_cutter() {
    // Rounded-corner basin with a large chamfer at the floor edge.
    x0 = DECK; x1 = L - RIM; y0 = RIM; y1 = W - RIM;
    r = 3;
    hull() {
        for (x = [x0 + r, x1 - r], y = [y0 + r, y1 - r])
            translate([x, y, FLOOR]) ccyl(h = H, r = r, c = 2.5, bottom = true);
    }
}

module faucet() {
    // Faucet nub centred on the end deck.
    translate([DECK / 2 - 0.5, W / 2, H - 0.01]) ccyl(h = 3, d = 2.6);
    // Spout: block resting on the deck, pointing toward the basin and
    // stopping at the basin edge (nothing hangs over the cavity).
    translate([DECK / 2 - 1.5, W / 2 - 1, H - 0.01]) cbox([DECK / 2 + 1.4, 2, mf(1.8)]);
    // Hot / cold handles either side.
    for (dy = [-5, 5]) translate([DECK / 2 - 0.5, W / 2 + dy, H - 0.01]) ccyl(h = mf(1.6), d = 2);
}

module model() {
    if (DETAILED) {
        difference() {
            cbox([L, W, H]);
            basin_cutter();
            // Drain dimple in the basin floor.
            translate([DECK + 4, W / 2, FLOOR - mg(0.8)]) cylinder(h = 2, d = 2.5);
        }
        faucet();
    } else {
        cbox([L, W, H]);
    }
}

figure() model();
