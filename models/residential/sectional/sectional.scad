include <../../../lib/figure.scad>
// @name: L-Shaped Sectional

// L-shaped sectional in the sofa_3seat style: 108 wide along the back wall
// (high y) with a 36-deep return on the right running forward to the front.
W = 108; L = 84;         // overall footprint
D = 36;                  // seat depth of each run
H = 34;
ARM_W = 6;   ARM_H = 25;
BACK_D = 8;
BASE_H = 8;
SEAT_H = 18;

XR = W - D;              // return starts here (72)
YM = L - D;              // main run starts here (48)
XB = W - BACK_D;         // inner face of the return back (100)
YB = L - BACK_D;         // inner face of the main back (76)
BD = 6;                  // back cushion depth
CH = DETAILED ? 1.5 : undef;

// Seat cushion at [x, y] of size [sx, sy], plus a back cushion box.
module cushion(p, s) translate([p[0], p[1], 11.5]) cbox([s[0], s[1], SEAT_H - 11.5], c = 1.5);
module back_cushion(p, s) translate([p[0], p[1], SEAT_H - 0.5]) cbox([s[0], s[1], 13], c = 1.5);

module model() {
    // Solid base.
    translate([0, YM, 0]) cbox([W, D, BASE_H]);
    translate([XR, 0, 0]) cbox([D, L, BASE_H]);
    // Backs along the wall and along the right side.
    translate([0, YB, 0]) cbox([W, BACK_D, H], c = CH);
    translate([XB, 0, 0]) cbox([BACK_D, L, H], c = CH);
    // Arms: left end of the main run, front end of the return.
    translate([0, YM, 0]) cbox([ARM_W, D, ARM_H], c = CH);
    translate([XR, 0, 0]) cbox([D, ARM_W, ARM_H], c = CH);

    if (!DETAILED) {
        translate([ARM_W - 0.5, YM, 0]) cbox([XB - ARM_W + 1, D - BACK_D + 0.5, SEAT_H]);
        translate([XR, ARM_W - 0.5, 0]) cbox([D - BACK_D + 0.5, YM - ARM_W + 1, SEAT_H]);
    } else {
        gap = mg(0.75);
        // Seat decks.
        translate([ARM_W - 0.5, YM + 1, 0]) cbox([XB - ARM_W + 1, D - BACK_D, 12], bottom = false);
        translate([XR + 1, ARM_W - 0.5, 0]) cbox([D - BACK_D, YM - ARM_W + 1, 12], bottom = false);
        // Main run: three seat cushions plus a square corner cushion.
        mw = (XR - ARM_W - 3 * gap) / 3;
        for (i = [0 : 2]) {
            x = ARM_W + gap + i * (mw + gap);
            cushion([x, YM + 1], [mw, YB - YM - 1]);
            back_cushion([x, YB - BD + 0.5], [mw, BD]);
        }
        cushion([XR + gap, YM + gap], [XB - XR - gap, YB - YM - gap]);
        back_cushion([XR + gap, YB - BD + 0.5], [XB - BD + 0.5 - XR - 2 * gap, BD]);
        // Return: two seat cushions.
        rw = (YM - ARM_W - 2 * gap) / 2;
        for (j = [0 : 1]) {
            y = ARM_W + gap + j * (rw + gap);
            cushion([XR + 1, y], [XB - XR - 1, rw]);
            back_cushion([XB - BD + 0.5, y], [BD, rw]);
        }
        // Corner back cushion along the return, filling the inside corner.
        back_cushion([XB - BD + 0.5, YM + gap], [BD, YB + 0.5 - YM - gap]);
    }
}

figure() model();
