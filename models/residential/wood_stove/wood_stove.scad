include <../../../lib/figure.scad>
// @name: Wood Stove

// Cast-iron wood stove, 24 W x 24 D x 32 H body on short solid legs, with a
// framed door and a recessed glass window, an ash lip, a flue pipe rising
// from the top, and a stone hearth pad underneath. Prints upright: every
// recess ceiling is a 45° slope and the body bridges only the short span
// between the legs. Real-world inches.
W = 24;  D = 24;  H = 32;               // stove (legs to cooktop)
PAD = [38, 40, 1.6];                    // hearth pad
PAD_FRONT = 12;                         // pad in front of the stove
LEG_H = 5;  LEG = 3.5;                  // legs
TOP_T = 1.5;                            // cooktop plate
FLUE_D = 6;  FLUE_H = 30;               // pipe above the cooktop

sx = (PAD[0] - W) / 2;                  // stove origin on the pad
sy = PAD_FRONT;
z0 = PAD[2];

// Recess into the face y = yf: w x h at (x, z), depth dp, top ceiling at 45°.
module recess(x, z, w, h, dp, yf)
    hull() {
        translate([x, yf - 1, z]) cube([w, 1.01, h]);
        translate([x, yf, z]) cube([w, dp, h - dp]);
    }

// Bar on the face y = yf protruding p, with a 45° underside.
module bar(x, z, w, h, p, yf)
    hull() {
        translate([x, yf - p, z]) cbox([w, p + 0.3, h], bottom = false);
        translate([x, yf - 0.01, z - p]) cube([w, 0.3, h + p]);
    }

module model() {
    // Hearth pad.
    cbox(PAD, bottom = false);
    translate([sx, sy, z0]) {
        bz = DETAILED ? LEG_H : 0;
        if (DETAILED)
            for (x = [0.5, W - 0.5 - LEG], y = [0.5, D - 0.5 - LEG])
                translate([x, y, -0.01]) cbox([LEG, LEG, LEG_H + 0.5], bottom = false);
        // Ash-pan belly between the legs: slopes up at 45° to the body.
        if (DETAILED) hull() {
            translate([0.5 + LEG_H, 1 + LEG_H, -0.01]) cube([W - 1 - 2 * LEG_H, D - 1.5 - 2 * LEG_H, 0.01]);
            translate([0.5, 1, LEG_H]) cube([W - 1, D - 1.5, 1]);
        }
        difference() {
            // Firebox body, front face at y = 1 (cooktop overhangs it).
            translate([0.5, 1, bz - 0.3]) cbox([W - 1, D - 1.5, H - bz - TOP_T + 0.5]);
            if (DETAILED) {
                // Door panel inset and its glass window.
                recess(3, bz + 4, W - 6, H - bz - TOP_T - 7, 0.5, 1);
                recess(6, bz + 9, W - 12, H - bz - TOP_T - 15, 1.2, 1.5);
                // Side vents (45° V-grooves).
                for (z = [bz + 6 : 3 : H - 6]) translate([W - 0.5, 4, z])
                    rotate([0, 45, 0]) translate([-0.5, 0, -0.5]) cube([1, D - 8, 1]);
            }
        }
        // Cooktop with a 45° chamfered rim projecting 1 all round.
        hull() {
            translate([0.5, 1, H - TOP_T - 1.2]) cube([W - 1, D - 1.5, 0.01]);
            translate([0, 0, H - TOP_T]) cbox([W, D, TOP_T], bottom = false);
        }
        if (DETAILED) {
            // Door frame lip, ash lip and handle.
            bar(2, bz + 0.5, W - 4, 2, 1.2, 1);
            translate([W - 6, 1.5, bz + 14]) bar(0, 0, mf(1.5), 6, 1.6, 0);
            // Flue collar.
            translate([W / 2, D * 0.6, H - 0.01]) ccyl(1.5, d = FLUE_D + 2, bottom = false);
        }
        // Flue pipe, with a damper ring.
        translate([W / 2, D * 0.6, H - 0.01]) ccyl(FLUE_H, d = FLUE_D, bottom = false);
        if (DETAILED) translate([W / 2, D * 0.6, H + 12]) {
            cylinder(h = 0.81, r1 = FLUE_D / 2, r2 = FLUE_D / 2 + 0.8);
            translate([0, 0, 0.8]) ccyl(1.2, d = FLUE_D + 1.6, bottom = false);
        }
    }
}

figure() model();
