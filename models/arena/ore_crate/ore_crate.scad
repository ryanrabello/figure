include <../../../lib/figure.scad>
// @name: Ore Crate

// Original armored supply crate, 36 x 24 x 24, with proud corner guards,
// a lid seam groove and recessed side grips. Faceted crystal shards
// (hexagonal prisms with pointed tops) rise out of an opening in the lid.
// Every shard leans at most 30° and is rooted in the crate, so the shards
// print without supports.
L = 36;  W = 24;  H = 24;
G  = 0.8;            // corner guard proud
CG = 6;              // corner guard leg length
SEAM = 19;           // lid seam height
OX = 8; OY = 6; OL = 20; OW = 12; OD = 3;   // top opening (x, y, length, width, depth)

// [x, y, radius, length, lean, lean direction]
SHARDS = [[18, 12, 2.6, 15, 0, 0],
          [13, 10, 2.0, 11, 28, 200],
          [23, 14, 2.2, 12, 25, 20],
          [15, 15, 1.6,  9, 30, 120],
          [22, 9,  1.6,  8, 30, 300],
          [10, 13, 1.3,  6, 30, 160],
          [26, 12, 1.3,  6, 30, 0]];

module shard(r, len) {
    rr = max(r, mf(1) / 2);
    hull() {
        cylinder(h = len, r = rr, $fn = 6);
        translate([0, 0, len]) cylinder(h = rr * 0.9, r = mf(0.8) / 2, $fn = 6);
    }
}

module crate_body() {
    difference() {
        translate([G, G, 0]) cbox([L - 2 * G, W - 2 * G, H]);
        if (DETAILED) {
            // lid seam: V-groove all round
            for (y = [G, W - G]) translate([L / 2, y, SEAM])
                rotate([45, 0, 0]) cube([L + 2, 0.85, 0.85], center = true);
            for (x = [G, L - G]) translate([x, W / 2, SEAM])
                rotate([0, 45, 0]) cube([0.85, W + 2, 0.85], center = true);
            // recessed grips on the short ends, 45° top
            for (x = [G - 1, L - G + 1]) translate([x, W / 2, 13]) hull() {
                translate([-1.2, -4, 0]) cube([2.4, 8, 2]);
                translate([-0.01, -4, 0]) cube([0.02, 8, 3.2]);
            }
        }
        // top opening, chamfered rim
        translate([OX, OY, H - OD]) hull() {
            cube([OL, OW, OD + 1]);
            translate([-0.8, -0.8, OD]) cube([OL + 1.6, OW + 1.6, 1]);
        }
    }
    // corner guards: L-shaped, full height (top and bottom chamfered)
    for (x = [0, 1], y = [0, 1]) {
        px = x ? L - CG : 0;  py = y ? W - CG : 0;
        translate([px, py, 0]) {
            translate([0, y ? CG - 1.6 : 0, 0]) cbox([CG, 1.6, H]);
            translate([x ? CG - 1.6 : 0, 0, 0]) cbox([1.6, CG, H]);
        }
    }
    // horizontal straps between the guards (front / back)
    // (45° underside, 0.3 chamfer on top)
    if (DETAILED) for (m = [0, 1]) for (z = [4, SEAM - 6])
        translate([0, W / 2, 0]) mirror([0, m, 0]) translate([CG - 0.5, -W / 2, z])
            rotate([90, 0, 90]) linear_extrude(L - 2 * CG + 1)
                polygon([[G + 0.2, 0], [G, 0], [0, G + 0.1], [0, 2.2], [0.3, 2.5], [G + 0.2, 2.5]]);
}

module model() {
    if (DETAILED) crate_body();
    else difference() {
        cbox([L, W, H]);
        translate([OX, OY, H - OD]) cube([OL, OW, OD + 1]);
    }
    // shards rooted on the opening floor (bottoms buried below it)
    for (s = SHARDS) translate([s[0], s[1], H - OD - 1.5])
        rotate([0, 0, s[5]]) rotate([0, s[4], 0])
            shard(DETAILED ? s[2] : max(s[2], 2), s[3] + 1.5);
}

figure() model();
