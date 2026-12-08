include <../../../lib/figure.scad>
// @name: Playground Slide

// Freestanding playground slide, about 26 x 116 x 78 in: a raked ladder at
// the back, a 48 in deck between two solid side panels that rise
// into guard walls, and a chute sloping down toward +y to a flat run-out.
// The chute's underside is a 45° V onto a centre web that reaches the
// ground, so it prints without support; the deck and rungs bridge between
// the side panels (about 23 in).
W = 26;                   // overall width (x)
PT = mf(1.6);             // side panel thickness
DZ = 48;  DT = mf(2);     // deck height / thickness
LADDER_RUN = 13;          // ladder rake (y) from the ground to the deck
DY0 = LADDER_RUN;  DY1 = DY0 + 24;   // deck extent
GUARD = 30;               // guard wall above the deck
CH_END = 103;  RUN_OUT = 12;   // chute bottom (y) and flat run-out
CH_Z = 10;                // chute floor at the bottom
WALL = 6;                 // chute side wall height above its floor
FLOOR = mf(2);            // chute floor thickness
CW = W;                   // chute outer width
CWALL = mf(1.5);          // chute side wall thickness
WEB = mf(2);              // centre web thickness

module cplate(t, k = 0.3) {   // convex (y, z) shape, thickness t along x
    hull() {
        translate([k, 0, 0]) rotate([90, 0, 90]) linear_extrude(t - 2 * k) children();
        rotate([90, 0, 90]) linear_extrude(t) offset(delta = -k) children();
    }
}
module copen(t) translate([-1, 0, 0]) rotate([90, 0, 90]) linear_extrude(t + 2) children();

module side_panel() {
    top = DZ + GUARD;
    s = LADDER_RUN / DZ;      // ladder rake: y per z
    difference() {
        cplate(PT) polygon([[0, 0], [DY1, 0], [DY1, top], [DY0 + s * (top - DZ), top]]);
        if (DETAILED) {
            // Opening under the deck (45° roof).
            copen(PT) polygon([[DY0 + 3, 3], [DY1 - 3, 3], [DY1 - 3, DZ - DT - 13], [(DY0 + DY1) / 2, DZ - DT - 3], [DY0 + 3, DZ - DT - 13]]);
            // Triangular opening inside the ladder stringer.
            copen(PT) polygon([[3 + 3 * s + 3, 3], [DY0 - 1, 3], [DY0 - 1, (DY0 - 1 - 3) / s - 6]]);
            // Window in the guard wall.
            wx0 = DY0 + s * GUARD + 4;  wx1 = DY1 - 4;
            copen(PT) polygon([[wx0, DZ + 6], [wx1, DZ + 6], [wx1, top - 5 - (wx1 - wx0) / 2], [(wx0 + wx1) / 2, top - 5], [wx0, top - 5 - (wx1 - wx0) / 2]]);
        }
    }
}

// Chute cross-section outline at (y, z = floor top): outer section with a
// 45° V underside to the web.
module chute_slice(y, z, d = 0.2) {
    hw = CW / 2;  zb = z - FLOOR;  v = hw - WEB / 2;
    translate([W / 2, y, 0]) rotate([90, 0, 0]) linear_extrude(d, center = true)
        polygon([[-hw, z + WALL], [hw, z + WALL], [hw, zb], [WEB / 2, zb - v], [-WEB / 2, zb - v], [-hw, zb]]);
}
module channel_slice(y, z, d = 0.2) {
    hw = CW / 2 - CWALL;
    translate([W / 2, y, 0]) rotate([90, 0, 0]) linear_extrude(d, center = true)
        polygon([[-hw, z], [hw, z], [hw, z + WALL + 2], [-hw, z + WALL + 2]]);
}

module chute() {
    y0 = DY1 - 0.5;  y1 = CH_END;  y2 = CH_END + RUN_OUT;
    intersection() {
        difference() {
            union() {
                hull() { chute_slice(y0, DZ); chute_slice(y1, CH_Z); }
                // Run-out: a solid block to the ground.
                translate([W / 2 - CW / 2, y1 - 1, 0]) cbox([CW, y2 - y1 + 1, CH_Z + WALL], bottom = false);
            }
            hull() { channel_slice(y0 - 1, DZ); channel_slice(y1, CH_Z); }
            translate([W / 2 - CW / 2 + CWALL, y1 - 1.5, CH_Z]) cube([CW - 2 * CWALL, y2 - y1 + 5, WALL + 2]);
        }
        translate([-1, 0, 0]) cube([W + 2, 200, 200]);
    }
    // Centre web from the V tip to the ground.
    v = CW / 2 - WEB / 2;
    translate([W / 2 - WEB / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(WEB)
        polygon([[y0, 0], [y1 + 1, 0], [y1 + 1, max(1, CH_Z - FLOOR - v + 0.5)], [y0, DZ - FLOOR - v + 0.5]]);
}

module model() translate([W, CH_END + RUN_OUT, 0]) rotate(180) {   // chute toward the viewer
    for (x = [0, W - PT]) translate([x, 0, 0]) side_panel();
    // Deck.
    translate([PT - 0.5, DY0 + 1, DZ - DT]) cbox([W - 2 * PT + 1, DY1 - DY0 - 1, DT]);
    // Ladder rungs along the rake.
    s = LADDER_RUN / DZ;
    for (z = [10 : 10 : DZ - 8])
        translate([PT - 0.5, 1.5 + s * z, z]) cbox([W - 2 * PT + 1, mf(1.75), mf(1.75)]);
    // Top bar over the chute entry.
    translate([0, DY1 - mf(2), DZ + GUARD - 4]) cbox([W, mf(2), 4]);
    chute();
}

figure() model();
