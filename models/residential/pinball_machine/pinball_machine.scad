include <../../../lib/figure.scad>
// @name: Pinball Machine
// @scales: 50 100

// Generic pinball machine (original design, no artwork), real-world inches.
// x = width (29), y = length (52, front at y = 0), z = height (76).
// The sloped playfield cabinet stands on four corner legs plus a central
// plinth whose 45° flare carries the cabinet floor (no bridges).
W = 29;  L = 52;
CAB_Z = 24;                  // cabinet floor
TOP_F = 36;  TOP_B = 40;     // cabinet top at front / back (slope)
BB_D = 10;  BB_H = 76;       // backbox depth, top
LEG = mf(2.5);
RAIL = 2;                    // side rails around the glass
PX0 = 9;  PY0 = 10;          // plinth inset (x, y); flare rise must be >= both
FLARE = 10;

function top_z(y) = TOP_F + (TOP_B - TOP_F) * y / L;

module cabinet() {
    hull() {
        translate([0, 0, CAB_Z]) cbox([W, 1.5, TOP_F - CAB_Z], c = 0.8);
        translate([0, L - 1.5, CAB_Z]) cbox([W, 1.5, TOP_B - CAB_Z], c = 0.8);
    }
}

module glass_cut(depth) {
    hull() {
        translate([RAIL, 4, top_z(4) - depth]) cube([W - 2 * RAIL, 0.01, depth + 2]);
        translate([RAIL, L - BB_D - 0.5, top_z(L - BB_D - 0.5) - depth]) cube([W - 2 * RAIL, 0.01, depth + 2]);
    }
}

module model() {
    // Legs (with small leveler feet) and the plinth with its 45° flare.
    for (x = [0, W - LEG], y = [0.5, L - LEG - 0.5]) {
        translate([x, y, 0]) cbox([LEG, LEG, CAB_Z + 0.5], c = 0.5);
        if (DETAILED) translate([x + LEG / 2, y + LEG / 2, 0]) ccyl(h = 1.2, d = LEG + 0.8, c = 0.4);
    }
    translate([PX0, PY0, 0]) cbox([W - 2 * PX0, L - 2 * PY0, CAB_Z - FLARE + 0.5], bottom = false);
    hull() {
        translate([PX0, PY0, CAB_Z - FLARE]) cube([W - 2 * PX0, L - 2 * PY0, 0.01]);
        translate([0.5, 0.5, CAB_Z]) cube([W - 1, L - 1, 0.01]);
    }

    difference() {
        cabinet();
        if (DETAILED) {
            glass_cut(1.5);
            g = mg(0.9);
            // Coin door outline on the front.
            translate([W / 2 - 4.5, -1, CAB_Z + 2]) difference() {
                cube([9, 1 + 0.8, 8]);
                translate([g, -1, g]) cube([9 - 2 * g, 4, 8 - 2 * g]);
            }
            for (x = [W / 2 - 2, W / 2 + 2 - g]) translate([x, -1, CAB_Z + 5]) cube([g, 1.8, 2.4]);
        }
    }
    if (DETAILED) {
        // Playfield toys under the glass: three pop bumpers, two flippers,
        // two slingshots.
        for (p = [[W / 2, 34], [W / 2 - 5, 28], [W / 2 + 5, 28]])
            translate([p[0], p[1], top_z(p[1]) - 1.6]) ccyl(h = 1.2, d = 3.2, c = 0.4);
        for (s = [-1, 1]) {
            translate([W / 2 + s * 5.5, 9, top_z(9) - 1.6]) rotate(s * 20 + (s > 0 ? 180 : 0))
                translate([0, -mf(1) / 2, 0]) cbox([4, mf(1), 0.9], c = 0.3);
            translate([W / 2 + s * 8 - 1.5, 13, top_z(13) - 1.6]) cbox([3, 5, 0.9], c = 0.3);
        }
        // Lockdown bar across the front.
        translate([0, 0, TOP_F - 0.5]) cbox([W, 4, 1.4], c = 0.5);
        // Flipper buttons on the sides, plunger on the front right.
        for (x = [-0.8, W - 0.4]) translate([x, 4, TOP_F - 4]) cbox([1.2, mf(1.6), mf(1.6)], c = 0.3);
        translate([W - 5, -1.6, TOP_F - 4]) hull() {
            cbox([mf(1.6), 2, mf(1.6)], c = 0.3);
            translate([0, 1.6, -1.6]) cube([mf(1.6), 0.4, mf(1.6) + 1.6]);
        }
    }

    // Backbox on the rear of the cabinet.
    by = L - BB_D;
    difference() {
        translate([0, by, top_z(by) - 2]) cbox([W, BB_D, BB_H - top_z(by) + 2], c = DETAILED ? 0.8 : undef);
        if (DETAILED) {
            // Backglass (blank) and score display recesses.
            translate([2.5, by - 1, BB_H - 22]) cube([W - 5, 1.6, 18]);
            translate([6, by - 1, top_z(by) + 1.5]) cube([W - 12, 1.6, 4.5]);
        }
    }
    if (DETAILED)   // speaker grille bumps beside the display
        for (x = [2.5, W - 5]) translate([x, by - 0.6, top_z(by) + 2.5]) cbox([2.5, 1, 2.5], c = 0.3);
}

figure() model();
