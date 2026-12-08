include <../../../lib/figure.scad>
// @name: Laptop
// @scales: 50

// Open 13-inch laptop, 12 x 8.5 footprint. x = width, y = depth (front at
// y = 0), z = height. The lid hinges at the back edge and leans back 18°
// from vertical, so its underside is far inside 45°. Base and lid are
// thickened to >= 0.8 mm printed; keyboard, trackpad and screen are
// shallow recesses. Real-world inches.

W  = 12;   D = 8.5;
BT = mf(1.0);            // base thickness
LT = mf(1.0) + 0.4;      // lid thickness (screen recess 0.4 deep)
LH = 8.0;                // lid height
TILT = 18;               // degrees back from vertical
RD = 0.4;                // recess depth (0.2 mm printed)
M  = mf(0.5);            // margins around recesses

module lid() {
    difference() {
        translate([0, -LT, 0]) cbox([W, LT, LH], bottom = false);
        if (DETAILED)
            translate([M, -LT - 1, M + 0.4]) cube([W - 2 * M, RD + 1, LH - 2 * M - 0.4]);
    }
}

module model() {
    difference() {
        cbox([W, D, BT]);
        if (DETAILED) {
            // Keyboard well.
            translate([M, D - M - 3.2, BT - RD]) cube([W - 2 * M, 3.2, 1]);
            // Trackpad, a minimum gap in front of the keyboard.
            translate([W / 2 - 2.0, M, BT - RD])
                cube([4.0, D - 2 * M - 3.2 - mg(0.8), 1]);
        }
    }
    // Lid, hinged at the back top edge.
    translate([0, D, BT - 0.8]) rotate([-TILT, 0, 0]) lid();
}

figure() model();
