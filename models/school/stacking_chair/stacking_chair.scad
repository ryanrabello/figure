include <../../../lib/figure.scad>
// @name: Classroom Stacking Chair

// Classroom stacking chair, 16 in seat height (grades 3-5 size), about
// 17 x 20 x 29 in. Front at y = 0. A one-piece moulded shell (seat with a
// waterfall front, a cove into a slightly reclined back with a hand hole)
// on two sled-style side panels with pointed (45°) openings.
W  = 17;                  // overall width
SZ = 16;                  // seat height (top of shell)
ST = mf(1.25);            // shell thickness
H  = 29;                  // top of the back
PT = mf(1.25);            // side panel thickness (x)
PIN = 0.75;               // panel inset from the shell's sides
SD = 16;                  // seat depth
TILT = 10;                // back recline, degrees from vertical
RUNNER = 2;               // sled runner height

// Side panel profile (y, z): sled runner, raked front leg, back leg.
PANEL = [[0.5, 0], [17.5, 0], [16, SZ - ST + 0.3], [2, SZ - ST + 0.3]];
OPEN  = [[3.5, RUNNER], [14.5, RUNNER], [14.5, 7.5], [9, 13], [3.8, 7.8]];

module plate(t) rotate([90, 0, 90]) linear_extrude(t) children();

module panel() {
    difference() {
        hull() {   // chamfered plate (flat on the bed)
            translate([0.3, 0, 0]) plate(PT - 0.6) polygon(PANEL);
            plate(PT) offset(delta = -0.3) polygon(PANEL);
        }
        if (DETAILED) translate([-1, 0, 0]) plate(PT + 2) polygon(OPEN);
    }
}

// Back shell: a plate reclined by TILT, hinged at the rear of the seat.
module back(d = 0) {
    translate([0, SD - 1.5, SZ - ST]) rotate([-TILT, 0, 0])
        translate([d, 0, 0]) cbox([W - 2 * d, ST, H - SZ + ST + 0.5], c = 0.6);
}

module model() {
    for (x = [PIN, W - PIN - PT]) translate([x, 0, 0]) panel();
    difference() {
        union() {
            // Seat with a waterfall front edge.
            hull() {
                translate([0, 1, SZ - ST]) cbox([W, SD - 1, ST], c = 0.6);
                translate([0, 0, SZ - ST - 0.8]) cbox([W, 1.5, ST], c = 0.6);
            }
            back();
            // Cove between seat and back (one-piece shell look).
            hull() {
                translate([0.1, SD - 4, SZ - ST]) cbox([W - 0.2, 3, ST], c = 0.6);
                translate([0.1, SD - 1.5, SZ - ST]) rotate([-TILT, 0, 0]) cbox([W - 0.2, ST, 4], c = 0.6);
            }
        }
        if (DETAILED) {
            // Hand hole near the top of the back.
            translate([0, SD - 1.5, SZ - ST]) rotate([-TILT, 0, 0])
                translate([W / 2 - 3, -1, H - SZ - 4]) cube([6, ST + 2, 1.8]);
            // Shallow seat dish.
            translate([2, 2.5, SZ - mm2in(0.3)]) cube([W - 4, SD - 6, 1]);
        }
    }
}

figure() model();
