include <../../../lib/figure.scad>
// @name: Hand Truck
// @scales: 50 100

// Two-wheel hand truck (dolly) parked upright on its nose plate and wheels,
// nose plate at y = 0. Wheels have flat 45° contact patches; the axle is a
// short bridge between them and the brackets taper at 45°.
W  = 18;            // frame width
H  = 48;            // frame height
RS = 2;             // rail section
RY = 8;             // rail front face
NP = mf(0.75);      // nose plate thickness
WR = 5;             // wheel radius
WW = 2.5;           // wheel width
AY = RY + RS + 4;   // axle y

// Wheel with axis along x, flat 45° contact patch. x0 = left face.
module wheel(x0, y, r, w) {
    k = ch([2*r, 2*r, w]);
    translate([x0, y, r]) rotate([0, 90, 0])
    hull() {
        translate([0, 0, k]) cylinder(h = w - 2*k, r = r);
        cylinder(h = w, r = r - k);
        // tangent patch on the floor (local +x is world -z)
        translate([r - 0.01, -0.414 * r + k, 0]) cube([0.01, 2 * (0.414 * r - k), w]);
    }
}

module model() {
    // nose plate
    cbox([W, RY + RS, NP], bottom = false);
    if (DETAILED) {
        // rails and cross bars
        for (x = [0.5, W - 0.5 - RS]) translate([x, RY, 0]) cbox([RS, RS, H], bottom = false);
        for (z = [14, 26, 38]) translate([0.5, RY + 0.25, z]) cbox([W - 1, mf(1.5), mf(1.5)]);
        // handle bar
        translate([0, RY - 0.2, H - 2.5]) cbox([W, RS + 0.4, 2.5]);
        // axle brackets: 45° gussets from the rails back to the axle
        for (x = [0.5, W - 0.5 - RS]) hull() {
            translate([x, RY, 0]) cube([RS, RS, 11]);
            translate([x, AY - 1.5, WR - 2]) cube([RS, 3, 4]);
        }
        // axle and wheels
        translate([-WW + 0.5, AY - 0.8, WR - 0.8]) cbox([W + 2*WW - 1, mf(1.6), mf(1.6)]);
        wheel(-WW, AY, WR, WW);
        wheel(W, AY, WR, WW);
    } else {
        translate([0, RY, 0]) cbox([W, RS, H], bottom = false);
        hull() {
            translate([0, RY, 0]) cube([W, RS, 11]);
            translate([0, AY - 2, 0]) cbox([W, 4, 2 * WR], bottom = false);
        }
    }
}

figure() model();
