include <../../../lib/figure.scad>
// @name: Treadmill

// Motorized treadmill, about 80 x 35 x 55 in. Length along x: motor hood
// and console at x = 0, the runner faces -x. The deck sits on the floor
// between raised side rails. Two uprights rise from the hood to a console
// whose underside slopes at 45° toward the runner. Side handrails grow out
// of the uprights on 45° webs.
L = 80;  W = 35;  H = 55;
DZ = 7;                   // belt height
RW = 3.5;                 // side rail width
UW = max(2.5, mf(1));     // upright / handrail thickness (y)
C = 0.4;

// Side profile (x, z) extruded across y from y0 to y0 + w, edges chamfered.
module xz(pts, y0, w, c = C) hull() {
    translate([0, y0 + w - c, 0]) rotate([90, 0, 0]) linear_extrude(w - 2 * c) polygon(pts);
    translate([0, y0 + w, 0]) rotate([90, 0, 0]) linear_extrude(w) offset(delta = -c) polygon(pts);
}

HOOD = [[0, 0], [15, 0], [15, 9], [12, 12], [1, 12], [0, 11]];
UPR  = [[4, 9], [9, 9], [12, 44], [7, 44]];
CONS = [[7, 43], [12, 43], [21, 52], [21, H], [8, H], [6, 53]];
RAIL = [[10, 24], [11.5, 24], [27.5, 40], [27.5, 42], [10.5, 42]];

module model() {
    if (DETAILED) {
        difference() {
            union() {
                // deck frame (belt level) and raised side rails
                translate([8, 0, 0]) cbox([L - 8, W, DZ], bottom = false);
                for (y = [0, W - RW]) translate([10, y, 0]) cbox([L - 12, RW, DZ + 1.5], bottom = false);
                // rear roller cap
                translate([L - 3, 0, 0]) cbox([3, W, DZ + 1], bottom = false);
                xz(HOOD, 0, W);
            }
            // belt slat grooves
            for (x = [18 : 4 : L - 6]) translate([x, RW + 0.5, DZ - 0.4]) cube([mg(0.6), W - 2 * RW - 1, 1]);
            // hood vents
            for (x = [3 : 2 : 11]) translate([x, 5, 12 - 0.5]) cube([mg(0.6), W - 10, 1]);
        }
        for (y = [0, W - UW]) {
            xz(UPR, y, UW);
            xz(RAIL, y, UW);
        }
        difference() {
            xz(CONS, 0, W);
            // display recess on the tilted top face
            translate([11, W / 2 - 8, H - 0.8]) cube([7, 16, 2]);
            // key pads either side of the display
            for (y = [3.5, W - 6.5]) translate([12, y, H - 0.5]) cube([5, 3, 1]);
        }
        // grip handlebar across the console front, 45° underside
        xz([[19, 47], [23, 51], [23, 53], [21, 53]], 4, W - 8);
    } else {
        translate([0, 0, 0]) cbox([L, W, DZ], bottom = false);
        xz(HOOD, 0, W);
        for (y = [0, W - mf(UW)]) { xz(UPR, y, mf(UW)); xz(RAIL, y, mf(UW)); }
        xz(CONS, 0, W);
    }
}

figure() model();
