include <../../../lib/figure.scad>
// @name: Basketball Hoop
// @scales: 50 100

// Schoolyard basketball hoop with a 10 ft rim. A square gooseneck pole on
// a weighted base: the pole rises, then bends forward at 45° to the back
// of a fan-shaped backboard (54 in wide) whose lower corners are 45°
// chamfers, so the board grows out of the arm without support. The rim is
// a ring on a solid net cone that narrows down onto a 45° bracket on the
// board. Court side at -y.
RIM_Z = 120;              // 10 ft
BOARD_W = 54;  BOARD_TOP = 150;
BT = max(2, mf(1));       // board thickness
PS = max(5, mf(1));       // pole section
BASE = [32, 50, 12];      // base footprint (x, y) and height
ARM = 30;                 // 45° offset of the gooseneck
BOARD_Y = -ARM - PS / 2;  // board back face
VB = 82;                  // bottom of the board's 45° V
RIM_D = 18;  RIM_R = 1.5 + RIM_D / 2;
NET_D = 12;  NET_Z = 106; // net bottom

module model() {
    // Weighted base, slightly tapered.
    hull() {
        translate([-BASE[0] / 2, -6, 0]) cbox([BASE[0], BASE[1], 3], c = 1, bottom = false);
        translate([-BASE[0] / 2 + 3, -3, 0]) cbox([BASE[0] - 6, BASE[1] - 6, BASE[2]], c = 1.5, bottom = false);
    }
    // Pole: vertical, then 45° forward to the board, then up its back.
    z1 = VB - ARM;
    translate([-PS / 2, -PS / 2, 0]) cbox([PS, PS, z1 + PS / 2], bottom = false);
    hull() {
        translate([-PS / 2, -PS / 2, z1 - PS / 2]) cbox([PS, PS, PS]);
        translate([-PS / 2, -PS / 2 - ARM, z1 + ARM - PS / 2]) cbox([PS, PS, PS]);
    }
    translate([-PS / 2, BOARD_Y - 0.5, VB - PS / 2]) cbox([PS, PS / 2 + 0.5, 40]);
    // Fan backboard: flat top, vertical sides, 45° lower corners down to VB.
    yf = BOARD_Y - BT;        // board front face
    hb = BOARD_W / 2;
    tip = PS / 2 + 1;
    pts = [[-tip, VB], [tip, VB], [hb, VB + hb - tip], [hb, BOARD_TOP], [-hb, BOARD_TOP], [-hb, VB + hb - tip]];
    difference() {
        hull() {
            translate([0, BOARD_Y, 0]) rotate([90, 0, 0]) linear_extrude(BT) offset(delta = -0.4) polygon(pts);
            translate([0, BOARD_Y - 0.4, 0]) rotate([90, 0, 0]) linear_extrude(BT - 0.8) polygon(pts);
        }
        if (DETAILED) {
            // Shooter's square above the rim: V grooves on the face.
            sq = [24, 18];  z0 = RIM_Z + 1;
            g = mg(0.6);
            for (z = [z0, z0 + sq[1]])
                translate([0, yf, z]) rotate([45, 0, 0]) cube([sq[0] + g, g, g], center = true);
            for (x = [-sq[0] / 2, sq[0] / 2])
                translate([x - g / 2, yf - g / 2, z0]) cube([g, g, sq[1]]);
            // Border groove inside the edge.
            translate([-hb + 3, yf, BOARD_TOP - 3]) rotate([45, 0, 0]) cube([BOARD_W - 6, g, g], center = false);
        }
    }
    // Net cone + 45° bracket + rim, all one hull below the ring, so every
    // underside is 45° or steeper.
    ry = yf - 2 - RIM_R;
    hull() {
        translate([0, ry, RIM_Z - 0.5]) cylinder(h = 0.5, r = RIM_D / 2);
        translate([0, ry, NET_Z]) cylinder(h = 0.5, r = NET_D / 2);
        translate([-PS / 2 + 0.5, yf - 0.5, VB + 2]) cube([PS - 1, 1, RIM_Z - VB - 2]);
    }
    // Rim ring (chamfered underside) with the net opening at the top.
    difference() {
        translate([0, ry, RIM_Z - 1.5]) ccyl(h = mf(1.5) + 1.5, r = RIM_R, c = 1.4);
        translate([0, ry, RIM_Z - 6]) cylinder(h = 6 + mf(1.5) + 0.01, r1 = 2, r2 = RIM_D / 2);
    }
}

figure() model();
