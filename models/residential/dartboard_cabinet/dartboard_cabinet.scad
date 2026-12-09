include <../../../lib/figure.scad>
// @name: Dartboard Cabinet
// @scales: 50

// Generic wall-mounted dartboard cabinet with both doors swung open flat
// against the wall, real-world inches. x = width with doors open (48), y =
// depth off the wall (4, front at y = 0, wall at y = D), z = height (28).
// Printed on its back (wall side down), so every detail faces up.
CW = 24;  H = 28;  D = 4;    // cabinet box
DW = CW / 2;                 // door width
DT = mf(1);                  // door thickness
WALL = mf(1);                // cabinet frame
BACK = mf(0.75);
BOARD_D = 18;                // dartboard diameter
BOARD_T = 1.5;               // dartboard proud of the cabinet back
W = CW + 2 * DW;
X0 = DW;                     // cabinet left edge
G = mg(0.9);                 // groove width

module ring(r0, r1, depth) {
    rotate([-90, 0, 0]) translate([0, 0, -1]) difference() {
        cylinder(h = depth + 1, r = r1, $fn = 64);
        translate([0, 0, -1]) cylinder(h = depth + 3, r = r0, $fn = 64);
    }
}

module board() {
    cx = X0 + CW / 2;  cz = H / 2;  y0 = D - BACK - BOARD_T;
    difference() {
        translate([cx, D - BACK + 0.5, cz]) rotate([90, 0, 0]) ccyl(h = BOARD_T + 0.5, d = BOARD_D, c = 0.4, bottom = false, $fn = 64);
        if (DETAILED) translate([cx, y0, cz]) {
            ring(7.6 - G, 7.6, 0.6);           // number ring edge
            ring(6.3, 6.3 + G, 0.6);           // double band
            ring(3.9, 3.9 + G, 0.6);           // treble band
            ring(0.9, 0.9 + G, 0.6);           // bull ring
            rotate([-90, 0, 0]) translate([0, 0, -1]) cylinder(h = 1.6, r = 0.35);  // bullseye
            // 20 segment ticks in the number ring.
            for (i = [0 : 19]) rotate([0, 360 / 20 * i + 9, 0])
                translate([-G / 2, -1, 7.9]) cube([G, 1.6, 0.9]);
        }
    }
}

module model() {
    // Cabinet box with its open front.
    difference() {
        translate([X0, 0, 0]) cbox([CW, D, H], c = 0.6);
        translate([X0 + WALL, -1, WALL]) cube([CW - 2 * WALL, D - BACK + 1, H - 2 * WALL]);
    }
    board();
    // Doors, open flat against the wall, inner faces showing.
    for (s = [0, 1]) {
        x = s ? X0 + CW - 0.3 : 0;
        difference() {
            translate([x, D - DT, 0]) cbox([DW + 0.3, DT, H], c = 0.4);
            if (DETAILED) {
                // Left door: chalk scoreboard panel. Right door: plain panel.
                inset = 2;
                translate([x + (s ? 0.3 : 0) + inset, D - DT - 1, inset + (s ? 0 : 0)])
                    cube([DW - 2 * inset, 1 + 0.5, H - 2 * inset - (s ? 8 : 0)]);
            }
        }
    }
    if (DETAILED) {
        // Three darts stored on the right door (pegs with flights).
        for (i = [0 : 2]) translate([X0 + CW + 3 + i * 3, D - DT + 0.2, H - 6]) {
            rotate([90, 0, 0]) ccyl(h = 1.8, d = mf(0.9), c = 0.2, bottom = false);
            translate([-mf(0.6) / 2, -1.8, -2.5]) cbox([mf(0.6), 1.6, 5], c = 0.2);
        }
        // Score columns on the chalk panel: two raised divider lines.
        for (dx = [DW / 2 - 0.4]) translate([dx, D - DT - 0.5, 4]) cbox([mf(0.8), 1.2, H - 8], c = 0.2);
    }
}

figure() lay_on_back(D) model();
