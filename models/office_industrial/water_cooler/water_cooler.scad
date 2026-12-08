include <../../../lib/figure.scad>
// @name: Water Cooler
// @scales: 50 100

// Bottle-top water cooler, front at y = 0: 12 x 12 x 40 cabinet with a
// dispensing recess and two taps, topped by an inverted 5-gallon bottle
// whose shoulder flares at 45° from the neck.
W = 12;  D = 12;  H = 40;
BR = 5.25;          // bottle radius
BH = 19;            // bottle height above the cabinet
G  = mg(0.8);  GD = 0.6;
TD = mf(1.5);       // tap depth

module bottle() translate([W/2, D/2, H - 0.5]) difference() {
    union() {
        ccyl(h = 1.5, d = 5);                                   // collar
        hull() {
            cylinder(h = 1, d = 3);                             // neck
            translate([0, 0, BR - 1.5 + 1]) ccyl(h = BH - (BR - 1.5) - 1, r = BR, bottom = false);
        }
    }
    // two V-grooved ribs around the bottle
    if (DETAILED) for (z = [BH * 0.55, BH * 0.78])
        translate([0, 0, z]) rotate_extrude($fn = 48)
            translate([BR, 0]) rotate(45) square(G, center = true);
}

module model() {
    if (DETAILED) {
        difference() {
            cbox([W, D, H]);
            // kick recess
            translate([-1, -1, -1]) cube([W + 2, 1.8, 2.5]);
            // dispensing recess, 45° ceiling
            hull() {
                translate([2, -1, 20]) cube([W - 4, 4, 6]);
                translate([2, -1, 20]) cube([W - 4, 1.01, 9]);
            }
            // side vent grooves
            for (z = [6 : 2 : 14]) for (x = [-1, W + 1 - 1 - GD])
                translate([x, 3, z - G/2]) cube([1 + GD, D - 6, G]);
        }
        // drip tray grille in the recess
        translate([2.5, 0.3, 20]) difference() {
            cbox([W - 5, 3, 1.5], bottom = false);
            for (x = [1.5 : 1.6 : W - 6]) translate([x, -1, 1]) cube([G * 0.6, 5, 1]);
        }
        // hot / cold taps on the front above the recess, 45° undersides
        for (x = [W/2 - 3, W/2 + 1.4]) hull() {
            translate([x, -TD, 31]) cbox([mf(1.6), TD + 0.5, 1.6]);
            translate([x, -0.01, 31 - TD]) cube([mf(1.6), 0.5, 1.6 + TD]);
        }
    } else {
        cbox([W, D, H]);
    }
    bottle();
}

figure() model();
