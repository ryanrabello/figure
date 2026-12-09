include <../../../lib/figure.scad>
// @name: Foosball Table

// Generic foosball table, real-world inches. x = length (56, goals at the
// ends), y = width (30), z = height (36 to the box rim).
// Rods lie on the field as ridges (no bridges); outside the box they are
// diamond (45°) sections, so the handles print as safe cantilevers.
W = 56;  D = 30;  H = 36;
BOX_Z = 26;                  // box floor
WALL = 2;                    // box walls
FIELD = H - 4;               // field level inside the box
ROD = mf(1.2);               // rod ridge size
LEGT = 5;                    // end leg panels (x thickness)
// Rod x positions and men per rod (1-2-5-3 per team, mirrored).
RODS = [[5, 1], [11.5, 2], [18, 3], [24.5, 5], [31.5, 5], [38, 3], [44.5, 2], [51, 1]];
// Which side the handle is on: team A handles at y < 0, team B at y > D.
function team(i) = (i == 0 || i == 1 || i == 3 || i == 5) ? -1 : 1;

// Diamond-section bar along y (a square turned 45°), size s across flats.
module diamond_y(len, s) {
    rotate([-90, 0, 0]) linear_extrude(len) rotate(45) square(s / sqrt(2) * [1, 1], center = true);
}

module model() {
    // Base: end leg panels, a central stretcher panel and a 45° belly that
    // carries the box floor.
    for (x = [0, W - LEGT]) {
        translate([x, 0, 0]) cbox([LEGT, D, BOX_Z + 0.5], c = DETAILED ? 0.8 : undef);
        if (DETAILED) translate([x + (x == 0 ? -0.5 : 0), -0.5, 0]) cbox([LEGT + 0.5, D + 1, 2.5]);   // feet
    }
    translate([1, D / 2 - 3, 0]) cbox([W - 2, 6, 16], bottom = false);
    hull() {
        translate([1, D / 2 - 3, 14]) cube([W - 2, 6, 0.01]);
        translate([1, 0, BOX_Z]) cube([W - 2, D, 0.01]);
    }

    difference() {
        translate([0, 0, BOX_Z - 0.5]) cbox([W, D, H - BOX_Z + 0.5], c = DETAILED ? 0.8 : undef);
        // Field (open box) and goal mouths in the end walls.
        translate([WALL, WALL, FIELD]) cube([W - 2 * WALL, D - 2 * WALL, 10]);
        if (DETAILED) {
            for (x = [-1, W - WALL - 1]) translate([x, D / 2 - 4, FIELD]) cube([WALL + 2, 8, 10]);
            // Centre line and centre circle grooves on the field.
            g = mg(0.8);
            translate([W / 2 - g / 2, WALL, FIELD - 0.5]) cube([g, D - 2 * WALL, 1]);
            translate([W / 2, D / 2, FIELD - 0.5]) difference() { cylinder(h = 1, r = 4); translate([0, 0, -1]) cylinder(h = 3, r = 4 - g); }
            // Score counter slots on top of the end walls.
        }
    }

    if (DETAILED) {
        for (i = [0 : len(RODS) - 1]) {
            x = RODS[i][0];  n = RODS[i][1];
            // Rod ridge across the field, resting on it.
            translate([x - ROD / 2, WALL - 0.5, FIELD - 0.3]) cbox([ROD, D - 2 * WALL + 1, ROD], c = 0.3);
            // Men: small upright blocks on the rod.
            sp = (D - 2 * WALL) / n;
            for (j = [0 : n - 1]) translate([x - 1, WALL + sp * (j + 0.5) - 0.9, FIELD - 0.3])
                cbox([2, mf(1.8), 3.2], c = 0.4);
            // Rod outside the box: diamond section at the box's mid-height,
            // ending in a handle, on the team's side.
            t = team(i);  hl = 9;  zr = FIELD + 1;
            translate([x, t < 0 ? -hl : D - 0.5, zr]) diamond_y(hl + 0.5, mf(1.2));
            translate([x, t < 0 ? -hl - 4 : D + hl - 0.5, zr]) diamond_y(4.5, mf(2.4));
            // Bumper stop on the other side (short diamond stub).
            translate([x, t < 0 ? D - 0.5 : -3, zr]) diamond_y(3.5, mf(1.2));
        }
    } else {
        // Rods as ridges on a flat field.
        for (r = RODS) translate([r[0] - ROD / 2, WALL - 0.5, FIELD - 0.3]) cbox([ROD, D - 2 * WALL + 1, ROD]);
    }
}

figure() model();
