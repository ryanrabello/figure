include <../../../lib/figure.scad>
// @name: Punching Bag

// Heavy bag on a freestanding stand, about 50 x 32 x 90 in. A square post
// rises from a base platform; a 45° brace and a top arm reach out over the
// bag. The 14 in x 42 in bag ends in a 45° tapered bottom that just touches
// the platform, its top straps meet at a ring, and a chain rises to the
// arm, so the arm is a short bridge from the post to the chain. Weight
// plates on a peg at the back keep the stand from tipping.
P = max(4, mf(1));            // post section
PH = 90;
BX = 24;  BR = 7;  BL = 42;   // bag centre x, radius, length
PZ = 2.5;                     // platform height
TIP = 2;                      // radius of the bag's flat bottom tip
BZ = PZ + (BR - TIP);         // bottom of the bag's cylinder
TOP = BZ + BL;
RING = TOP + 8;
AZ = 84;                      // arm bottom
CH = max(1.6, mf(1));

module model() {
    // platform
    translate([-14, -16, 0]) cbox([BX + BR + 4 + 14, 32, PZ], c = 0.6, bottom = false);
    // post
    translate([-P / 2, -P / 2, 0]) cbox([P, P, PH], c = 0.5, bottom = false);
    // arm (bridge from post to chain) and 45° brace
    translate([-P / 2, -P / 2, AZ]) cbox([BX + P / 2 + 3, P, 3.5], c = 0.5);
    hull() {
        translate([P / 2 - 0.3, -1, AZ - 16]) cube([0.3, 2, 2.5]);
        translate([P / 2 + 13, -1, AZ]) cube([2.5, 2, 0.3]);
    }
    // bag: 45° tapered bottom, cylinder, 45° top shoulder
    difference() {
        translate([BX, 0, 0]) union() {
            hull() {
                translate([0, 0, PZ - 0.01]) cylinder(h = 0.1, r = TIP);
                translate([0, 0, BZ]) cylinder(h = BL - 3, r = BR);
            }
            hull() {
                translate([0, 0, TOP - 3]) cylinder(h = 0.1, r = BR);
                translate([0, 0, TOP - 0.4]) cylinder(h = 0.4, r = BR - 2.6);
            }
        }
        if (DETAILED) {
            // stitched bands and a vertical seam
            for (z = [BZ + 6, TOP - 8]) translate([BX, 0, z]) rotate_extrude($fn = 48)
                translate([BR, 0]) rotate(45) square(mg(0.8), center = true);
            translate([BX - BR - 0.5, -mg(0.6) / 2, BZ + 2]) cube([1, mg(0.6), BL - 6]);
        }
    }
    // straps up to the ring, then the chain to the arm
    if (DETAILED) for (a = [45 : 90 : 315]) hull() {
        translate([BX + (BR - 1.5) * cos(a), (BR - 1.5) * sin(a), TOP - 1]) sphere(d = mf(1.2), $fn = 8);
        translate([BX + 0.6 * cos(a), 0.6 * sin(a), RING]) sphere(d = mf(1.2), $fn = 8);
    }
    else translate([BX, 0, TOP - 1]) cylinder(h = RING - TOP + 1, r1 = BR - 2.6, r2 = CH / 2);
    translate([BX - CH / 2, -CH / 2, RING - 1]) cbox([CH, CH, AZ - RING + 2], c = 0.3);
    if (DETAILED) for (z = [RING + 2 : 4 : AZ - 3]) translate([BX, 0, z]) rotate((z % 8) * 22.5)
        translate([-0.8, -CH / 2 - 0.4, 0]) cbox([1.6, CH + 0.8, 2.2], c = 0.3);   // chain links
    // weight plates on a peg at the back of the platform
    for (i = [0 : 1]) translate([-8, 0, PZ + i * 2 - 0.02]) ccyl(h = 2.04, r = 5.5, c = 0.4);
    translate([-8, 0, 0]) ccyl(h = PZ + 4 + 3, d = 2, c = 0.4);
}

figure() model();
