include <../../../lib/figure.scad>
// @name: Pallet Jack

// Manual pallet jack, forks lowered on the floor, tips at x = 0. The pump
// housing sits on the floor between two steer wheels (flat 45° contact
// patches), and the tiller handle leans back 15° from vertical.
FL = 48;            // fork length
W  = 27;            // overall fork width
TW = 7;             // tine width
TH = mf(3.25);      // tine height
HX = 55;            // pump / pivot x
HL = 40;            // handle length
HA = 15;            // handle lean
SH = mf(2);         // handle shaft section

// Wheel with axis along y, flat 45° contact patch. y0 = outer face.
module wheel(x, r, w, y0) {
    k = ch([2*r, 2*r, w]);
    translate([x, y0 + w, r]) rotate([90, 0, 0])
    hull() {
        translate([0, 0, k]) cylinder(h = w - 2*k, r = r);
        cylinder(h = w, r = r - k);
        translate([-0.414 * r + k, -r, 0]) cube([2 * (0.414 * r - k), 0.01, w]);
    }
}

module tines() for (y = [0, W - TW]) translate([0, y, 0]) hull() {
    translate([4, 0, 0]) cbox([FL - 4 + 1, TW, TH], bottom = false);
    translate([0, 1.5, 0]) cbox([5, TW - 3, TH * 0.6], bottom = false);  // tapered tip
}

module handle() translate([HX, W/2, 16]) rotate([0, HA, 0]) {
    translate([-SH/2, -SH/2, 0]) cbox([SH, SH, HL - 7]);
    // loop grip
    translate([-SH/2, -6, HL - 9]) difference() {
        cbox([SH, 12, 9], c = 0.6);
        translate([-1, mf(1.8), mf(1.8)]) cube([SH + 2, 12 - 2*mf(1.8), 9 - 2*mf(1.8)]);
    }
}

module model() {
    tines();
    if (DETAILED) {
        // rear frame joining the tines
        translate([FL - 4, 0, 0]) cbox([8, W, 5.5], bottom = false);
        // pump housing between the wheels
        translate([FL + 2, 7, 0]) cbox([12, W - 14, 12], bottom = false);
        translate([HX, W/2, 11]) ccyl(h = 6, d = 6);              // pump cylinder
        translate([HX, W/2, 16]) rotate([90, 0, 0]) translate([0, 0, -3]) cylinder(h = 6, d = 3.5); // pivot
        wheel(HX, 3.75, 2.5, 4.6);
        wheel(HX, 3.75, 2.5, W - 7.1);
        handle();
    } else {
        translate([FL - 4, 0, 0]) cbox([8, W, TH + 1], bottom = false);
        translate([FL + 2, 6, 0]) cbox([12, W - 12, 16], bottom = false);
        handle();
    }
}

figure() model();
