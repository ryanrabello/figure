include <../../../lib/figure.scad>
// @name: Cable Machine

// Functional trainer (dual cable column), about 62 x 30 x 86 in, front at
// y = 0. Two towers hold the weight stacks, visible through windows whose
// ceilings slope at 45°. A crossbar with a 45° front underside carries the
// pull-up bar, its span shortened by 45° knee braces. Each tower has an
// adjustable pulley carriage on a front rail, and a floor frame joins the
// towers.
W = 62;  D = 30;  H = 84;
TW = 12;  TY = 10;  TD = 18;          // tower width, front y, depth
RAIL = max(2, mf(1));
KB = 6;

module xz_prof(pts, x0, len) translate([x0, 0, 0]) rotate([90, 0, 90]) hull() {
    translate([0, 0, 0.4]) linear_extrude(len - 0.8) polygon(pts);
    linear_extrude(len) offset(delta = -0.4) polygon(pts);
}

module tower(x, inner) {
    rx = inner > 0 ? x + TW - RAIL / 2 - 0.3 : x + RAIL / 2 + 0.3;   // rail centre x
    difference() {
        translate([x, TY, 0]) cbox([TW, TD, H], c = 0.6, bottom = false);
        if (DETAILED) {
            // stack window, 45° ceiling
            hull() {
                translate([x + (inner > 0 ? 1.5 : RAIL + 1.5), TY - 1, 6]) cube([TW - RAIL - 3, 1 + 3, 60]);
                translate([x + (inner > 0 ? 1.5 : RAIL + 1.5), TY - 1, 6]) cube([TW - RAIL - 3, 1.01, 63]);
            }
        }
    }
    if (DETAILED) {
        // weight stack: plates with V grooves, then two guide rods above
        difference() {
            translate([x + (inner > 0 ? 2 : RAIL + 2), TY + 0.5, 6]) cube([TW - RAIL - 4, 2.6, 26]);
            for (z = [8 : 2 : 30]) translate([x + 2, TY + 0.5, z]) rotate([45, 0, 0]) cube([TW, 0.6, 0.6]);
        }
        for (dx = [2.6, TW - RAIL - 2.6 - mf(1)]) translate([x + dx + (inner > 0 ? 0 : RAIL), TY + 1.4, 31]) cube([mf(1), mf(1), 36]);
        // selector stem top plate
        translate([x + (inner > 0 ? 2 : RAIL + 2), TY + 0.5, 32]) cbox([TW - RAIL - 4, 2.6, 2], c = 0.3);
    }
    // front rail with a pulley carriage (45° flare top and bottom)
    translate([rx - RAIL / 2, TY - RAIL - 0.5, 3]) cbox([RAIL, RAIL + 1, H - 10], c = 0.4, bottom = false);
    cz = 40;
    hull() {
        translate([rx - RAIL / 2, TY - RAIL - 0.5, cz - 4]) cube([RAIL, 1, 1]);
        translate([rx - 2.5, TY - RAIL - 3, cz - 2]) cbox([5, 4, 4], c = 0.4);
        translate([rx - RAIL / 2, TY - RAIL - 0.5, cz + 4]) cube([RAIL, 1, 1]);
    }
    if (DETAILED) {
        // pulley wheel below the carriage, teardrop so it needs no support
        translate([rx, TY - RAIL - 1.5, cz - 4]) rotate([0, 90, 0]) hull() {
            cylinder(h = mf(1.4), r = 1.6, center = true);
            translate([-2.6, 0, 0]) cube([0.2, 0.2, mf(1.4)], center = true);
        }
        // top pulley housing cap
        hull() {
            translate([x + 1, TY - 0.01, H - 4]) cube([TW - 2, 0.1, 4]);
            translate([x + 2, TY - 3, H - 1.5]) cbox([TW - 4, 3.1, 2], c = 0.4);
        }
    }
}

module model() {
    tower(0, 1);  tower(W - TW, -1);
    // floor frame: rear rail and front feet
    translate([0, TY + TD - 4, 0]) cbox([W, 4, 3], c = 0.5, bottom = false);
    translate([0, TY + 4, 0]) cbox([W, 4, 3], c = 0.5, bottom = false);
    for (x = [0, W - TW]) translate([x, 2, 0]) cbox([TW, TY + 2, 2.5], c = 0.5, bottom = false);
    // crossbar with a 45° front underside reaching to the pull-up bar
    xz_prof([[TY + 3, H - 6], [TY + 10, H - 6], [TY + 10, H], [TY - 2, H], [TY - 2, H - 1]], TW - 0.5, W - 2 * TW + 1);
    if (DETAILED) translate([TW - 0.5, TY - 2, H - 0.8]) rotate([0, 90, 0]) translate([0, 0, 0])
        rotate(22.5) cylinder(h = W - 2 * TW + 1, d = 2.2 / cos(22.5), $fn = 8);
    // knee braces
    for (s = [0, 1]) translate([s ? W - TW : TW, TY + 4, 0]) mirror([s, 0, 0]) hull() {
        translate([-0.3, 0, H - 6 - KB]) cube([0.3, mf(2), KB + 0.3]);
        translate([KB - 0.1, 0, H - 6.1]) cube([0.1, mf(2), 0.4]);
    }
}

figure() model();
