include <../../../lib/figure.scad>
// @name: Reception Desk

// Reception desk, visitor side at y = 0. A tall front body carries the
// raised transaction counter (42 high); the staff work surface (29 high)
// sits behind it on an end panel and two drawer pedestals, so every knee
// space is a short bridge (<= 28 in). Counter overhangs taper at 45°.
W  = 96;  D = 30;
FB = 10;            // front body depth
CH = 42;            // transaction counter height
CT = mf(1.75);      // counter thickness
CO = 2;             // counter overhang, front and back
WS = 29;            // work surface height
WT = mf(1.5);
PL = mf(2);         // end panel thickness
G  = mg(0.8);  GD = 0.8;
AX = 64;            // accessible (lower) counter starts here
AH = 36;            // accessible counter height

// Horizontal V-groove across the front at height z.
module hgroove(z) {
    s = max(G, GD) * sqrt(2);
    translate([-1, 0, z]) rotate([0, 90, 0]) rotate([0, 0, 45])
        translate([-s/2, -s/2, 0]) cube([s, s, W + 2]);
}

// Counter slab from x0 to x1 with its top at h.
module slab(x0, x1, h) hull() {
    translate([x0, -CO, h - CT]) cbox([x1 - x0, FB + 2*CO, CT]);
    translate([x0 + 0.01, 0, h - CT - CO]) cube([x1 - x0 - 0.02, FB, 0.01]);
}

// High counter, plus a 36-high accessible section at the right end.
module counter() {
    slab(0, AX, CH);
    slab(AX, W, AH);
}

module model() {
    if (DETAILED) {
        difference() {
            union() {
                cbox([AX + 0.5, FB, CH - CT + 0.5], bottom = false);
                cbox([W, FB, AH - CT + 0.5], bottom = false);
            }
            // kick recess with a 45° top
            hull() {
                translate([-1, -1, -1]) cube([W + 2, 2.5, 4.5]);
                translate([-1, -1, -1]) cube([W + 2, 1.01, 6]);
            }
            for (z = [16, 26]) hgroove(z);
            translate([AX/2 - G/2, -1, 4]) cube([G, 1 + GD, CH - CT - 4]);
        }
        counter();
        // staff side: work surface on an end panel and two pedestals
        translate([0, FB - 0.5, WS - WT]) cbox([W, D - FB + 0.5, WT]);
        translate([0.5, FB - 0.5, 0]) cbox([PL, D - FB, WS - WT + 0.5], bottom = false);
        for (p = [[30, 16], [74, 21.5]]) translate([p[0], FB - 0.5, 0]) difference() {
            cbox([p[1], D - FB - 0.5, WS - WT + 0.5], bottom = false);
            for (z = [12, 20]) translate([-1, D - FB - 0.5 - GD, z - G/2]) cube([p[1] + 2, GD + 1, G]);
        }
    } else {
        cbox([AX + 0.5, FB, CH - CT + 0.5], bottom = false);
        cbox([W, FB, AH - CT + 0.5], bottom = false);
        counter();
        translate([0, FB - 0.5, 0]) cbox([W, D - FB + 0.5, WS], bottom = false);
    }
}

figure() model();
