include <../../../lib/figure.scad>
// @name: Mantel Clock
// @scales: 50

// Tambour mantel / desk clock, 14 wide x 5 deep x 10.8 tall: a stepped plinth
// and a humped tambour case with a round face recess on the front (y = 0),
// raised hour ticks at 12/3/6/9 and a centre hub; the case rim
// around the face is the bezel. Fits a bookcase opening.
// Real-world inches.

W = 13;  CD = 4.0;         // case width, depth
PW = 14; PD = 5.0; PH = 1.0;
H = 10.8;
HUMP_R = 5.0;
FACE_R = HUMP_R - mf(0.6) - 0.1;  FACE_Z = H - HUMP_R;
REC = 0.6;                  // face recess depth (0.3 mm printed)
TW = mf(0.6);               // tick width

// Side profile in x/z: low shoulders rising to a round hump.
module profile() {
    hull() {
        translate([-W / 2, 0]) square([W, 3.5]);
        translate([-W / 2 + 1.5, 0]) square([W - 3, 5]);
        translate([0, H - PH - HUMP_R]) circle(r = HUMP_R, $fn = 96);
    }
}

module model() {
    // Plinth.
    translate([-PW / 2, -0.5, 0]) cbox([PW, PD, PH]);
    difference() {
        translate([0, 0.0 + CD, PH]) rotate([90, 0, 0])
            hull() {
                // Front and back edges chamfered at 45°.
                k = 0.25;
                linear_extrude(CD) offset(delta = -k) profile();
                translate([0, 0, k]) linear_extrude(CD - 2 * k) profile();
            }
        if (DETAILED)
            translate([0, -1, FACE_Z]) rotate([-90, 0, 0])
                cylinder(h = REC + 1, r = FACE_R, $fn = 64);
    }
    if (DETAILED) {
        // Hour ticks from the bezel inward, flush with the case face.
        for (a = [0, 90, 180, 270])
            translate([0, 0, FACE_Z]) rotate([0, a, 0])
                translate([-TW / 2, 0, FACE_R - 1.6]) cube([TW, REC + 0.01, 1.7]);
        // Centre hub.
        translate([0, 0.01, FACE_Z]) rotate([-90, 0, 0])
            cylinder(h = REC, r = mf(0.6) / 2 + 0.05, $fn = 32);
    }
}

figure() model();
