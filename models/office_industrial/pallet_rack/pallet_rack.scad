include <../../../lib/figure.scad>
// @name: Pallet Rack

// One bay of selective pallet racking: two upright frames, a low ground
// deck and three beam levels, each a solid deck (bridges between frames).
W  = 96;     // bay width (x), outside of uprights
D  = 42;     // frame depth (y)
H  = 144;    // upright height
P  = mf(3);  // upright post section
BH = 4;      // beam height
BD = mf(2);  // beam depth
DK = mf(1.5);// deck thickness
LEVELS = [4, 52, 100, 144];   // top of each deck (first is the ground deck)

// Loads: [level index, slot 0/1]
LOADS = [[0, 0], [0, 1], [1, 0], [1, 1], [2, 1]];
PAL_W = 40; PAL_D = 40; PAL_H = 5.5; LOAD_H = 38;

module frame(x) {
    translate([x, 0, 0]) {
        for (y = [0, D - P]) translate([0, y, 0]) cbox([P, P, H], bottom = false);
        if (DETAILED) {
            // zigzag bracing in the frame plane, nodes at the beam levels
            bt = mf(1.6);
            for (i = [0 : len(LEVELS) - 2]) {
                z1 = LEVELS[i]; z2 = LEVELS[i + 1] - BH / 2;
                ya = (i % 2 == 0) ? P - bt : D - P;
                yb = (i % 2 == 0) ? D - P : P - bt;
                hull() {
                    translate([(P - bt) / 2, ya, z1 - bt]) cube([bt, bt, bt]);
                    translate([(P - bt) / 2, yb, z2 - bt]) cube([bt, bt, bt]);
                }
            }
            // foot plates
            for (y = [0, D - P]) translate([-0.75, y - 0.75, 0])
                cbox([P + 1.5, P + 1.5, mf(1)], bottom = false);
        }
    }
}

module level(zt) {
    if (zt <= LEVELS[0]) {
        translate([P - 0.5, 0, 0]) cbox([W - 2*P + 1, D, zt], bottom = false);
    } else {
        // front and back beams
        for (y = [0, D - BD]) translate([P - 0.5, y, zt - BH]) cbox([W - 2*P + 1, BD, BH]);
        // deck between them, flush with the beam tops
        translate([P - 0.5, BD - 0.5, zt - DK]) cube([W - 2*P + 1, D - 2*BD + 1, DK]);
    }
}

module load(zt, slot) {
    gap = (W - 2*P - 2*PAL_W) / 3;
    x = P + gap + slot * (PAL_W + gap);
    y = (D - PAL_D) / 2;
    translate([x, y, zt - 0.01]) {
        difference() {
            cbox([PAL_W, PAL_D, PAL_H + 0.01], bottom = false);       // pallet
            // fork pockets through the depth; their tops bridge between
            // the three stringers
            if (DETAILED) for (px = [4, 22]) translate([px, -1, -1])
                cube([14, PAL_D + 2, 1 + 3.5]);
        }
        translate([1, 1, PAL_H - 0.5]) cbox([PAL_W - 2, PAL_D - 2, LOAD_H]); // goods
    }
}

module model() {
    if (DETAILED) {
        frame(0);
        frame(W - P);
        for (z = LEVELS) level(z);
        for (l = LOADS) load(LEVELS[l[0]], l[1]);
    } else {
        // massing: end frames as slabs, decks, and load blocks
        for (x = [0, W - P]) cbox([P, D, H], bottom = false);
        for (z = LEVELS) level(z);
        for (l = LOADS) load(LEVELS[l[0]], l[1]);
    }
}

figure() model();
