include <../../../lib/figure.scad>
// @name: Charge Canister
// @scales: 50 100

// Original sci-fi charge canister, about 14 in across x 18 in tall: a
// chunky octagonal body on a base skirt, a proud grip ring, a two-step cap
// with a knob, and (at 1:50) a recessed screen panel, side latches and a
// groove line. Flats face +-x / +-y; the screen is on the front (y < 0).
D  = 14;     // across the flats of the skirt / grip ring
DB = 12.5;   // body across the flats
H  = 18;

// Octagonal prism, across-flats d, flats facing the axes, chamfered rims.
module oct(h, d, c = undef, bottom = true)
    rotate(22.5) ccyl(h = h, r = d / 2 / cos(22.5), c = c, bottom = bottom, $fn = 8);

module model() {
    difference() {
        union() {
            oct(2.2, D, bottom = false);                       // base skirt
            translate([0, 0, 1.5]) oct(12, DB);                // body
            translate([0, 0, 6]) oct(2.6, D, c = 0.85);        // grip ring (45° underside)
            translate([0, 0, 13]) oct(2.2, 11);                // cap step 1
            translate([0, 0, 15]) oct(2, 8);                   // cap step 2
            translate([0, 0, 16.5]) ccyl(h = H - 16.5, d = 4, $fn = 16);  // knob
            if (DETAILED) for (m = [0, 1]) mirror([m, 0, 0])   // side latches
                translate([DB / 2, 0, 9]) hull() {
                    translate([-0.5, -1.6, 1]) cbox([1.5, 3.2, 2.5]);
                    translate([-0.5, -1.6, 0]) cube([0.01, 3.2, 3.5]);
                }
        }
        if (DETAILED) {
            // recessed screen on the front flat, 45° top edge
            translate([0, -DB / 2, 9.6]) hull() {
                translate([-2, -1, 0]) cube([4, 1.8, 2.4]);
                translate([-2, -1, 0]) cube([4, 1, 3.2]);
            }
            // horizontal V-groove around the lower body
            translate([0, 0, 4]) rotate(22.5)
                rotate_extrude($fn = 8)
                    polygon([[(DB / 2 - 0.6) / cos(22.5), 0], [10, 4], [10, -4]]);
            // knob centre dimple
            translate([0, 0, H - 0.8]) cylinder(h = 1, r1 = 0.8, r2 = 1.8, $fn = 16);
        }
    }
}

figure() model();
