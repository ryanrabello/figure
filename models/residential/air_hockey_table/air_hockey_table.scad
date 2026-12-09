include <../../../lib/figure.scad>
// @name: Air Hockey Table

// Generic air hockey table, real-world inches. x = length (84), y = width
// (48), z = height (32 to the rim). Rimmed playing surface with a goal slot
// at each end, on a panel base whose 45° apron carries the top.
W = 84;  D = 48;  H = 32;
TOP_Z = 24;                  // bottom of the top box
RIM = 3;                     // rim width
SURF = DETAILED ? 1.5 : min(4, max(1.5, mm2in(0.4)));   // surface below rim
SKIRT = 10;                  // 45° apron
GOAL_W = 12;

module model() {
    // Base: panel cabinet on a plinth, 45° apron up to the top box.
    translate([SKIRT, SKIRT, 0]) cbox([W - 2 * SKIRT, D - 2 * SKIRT, TOP_Z - SKIRT + 2], bottom = false);
    hull() {
        translate([SKIRT, SKIRT, TOP_Z - SKIRT]) cube([W - 2 * SKIRT, D - 2 * SKIRT, 0.01]);
        translate([0, 0, TOP_Z]) cube([W, D, 0.01]);
    }
    if (DETAILED) {
        translate([SKIRT - 1.5, SKIRT - 1.5, 0]) cbox([W - 2 * SKIRT + 3, D - 2 * SKIRT + 3, 2.5], bottom = false);
        // Corner posts, proud of the panels.
        for (x = [SKIRT - 1, W - SKIRT - 4], y = [SKIRT - 1, D - SKIRT - 4])
            translate([x, y, 0]) cbox([5, 5, TOP_Z - SKIRT + 0.5], c = 0.8);
    }

    difference() {
        translate([0, 0, TOP_Z - 0.5]) cbox([W, D, H - TOP_Z + 0.5], c = DETAILED ? 1 : undef);
        // Playing surface.
        translate([RIM, RIM, H - SURF]) cube([W - 2 * RIM, D - 2 * RIM, SURF + 1]);
        if (DETAILED) {
            // Goal slots: through the end rims at surface level, open on top.
            for (x = [-1, W - RIM - 1])
                translate([x, (D - GOAL_W) / 2, H - SURF - 2]) cube([RIM + 2, GOAL_W, SURF + 3]);
            g = mg(0.8);  z = H - SURF - 0.5;
            // Centre line, centre circle and two goal creases (shallow grooves).
            translate([W / 2 - g / 2, RIM, z]) cube([g, D - 2 * RIM, 1]);
            translate([W / 2, D / 2, z]) difference() { cylinder(h = 1, r = 7); translate([0, 0, -1]) cylinder(h = 3, r = 7 - g); }
            for (x = [RIM, W - RIM]) translate([x, D / 2, z]) difference() {
                cylinder(h = 1, r = 10); translate([0, 0, -1]) cylinder(h = 3, r = 10 - g);
            }
            // Scoreboard window on the side of the top box.
            translate([W / 2 - 6, -1, TOP_Z + 1.5]) cube([12, 1.6, 3.5]);
        }
    }
    if (DETAILED) {
        // Two mallets and a puck.
        for (x = [12, W - 12]) translate([x, D / 2, H - SURF - 0.1]) {
            ccyl(h = 1.2, d = 4, c = 0.4); cylinder(h = 2.6, d = mf(1.8)); translate([0, 0, 2.2]) ccyl(h = 1.2, d = 2.2, c = 0.4);
        }
        translate([W / 2 + 10, D / 2 - 6, H - SURF - 0.1]) ccyl(h = 0.8, d = 3.2, c = 0.25);
    }
}

figure() model();
