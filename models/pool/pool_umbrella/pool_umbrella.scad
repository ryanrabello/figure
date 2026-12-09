include <../../../lib/figure.scad>
// @name: Pool Umbrella
// @scales: 50 100

// Market-style patio umbrella, 9 ft across, on a round weighted base. The
// octagonal canopy is a shallow cone on top; its underside is the steepest
// printable shape, a 45° cone widening upward from the pole (the octagon's
// flat facets come out a little steeper than 45°), so it prints upright
// with no supports. A small vent cap and finial sit on top.
R = 54;                       // canopy radius (to the corners)
ZE = 98;                      // canopy edge (hem bottom)
HEM = mf(2);                  // vertical hem
PITCH = 20;                   // top slope
ZT = ZE + HEM + R * tan(PITCH);   // canopy peak
POLE = mf(2.5);
BASE_D = 30;  BASE_H = 3;

module model() {
    // weighted base with a 45° hub
    ccyl(h = BASE_H, d = BASE_D, bottom = false);
    cylinder(h = BASE_H + 4, r1 = 6, r2 = POLE / 2 + 0.5);
    // pole, up into the canopy
    cylinder(h = ZE, d = POLE, $fn = 16);
    // canopy: octagonal lens (45° underside, shallow top)
    rotate(22.5) rotate_extrude($fn = 8)
        polygon([[0, ZE - R], [R, ZE], [R, ZE + HEM], [0, ZT]]);
    if (DETAILED) {
        // vent cap: a small octagon with a 45° underside, lifted on a collar
        rotate(22.5) rotate_extrude($fn = 8)
            polygon([[0, ZT - 10], [5, ZT - 10], [12, ZT - 3], [12, ZT - 1.5], [0, ZT + 3]]);
        // finial
        translate([0, 0, ZT + 1]) ccyl(h = 4, d = 2.6);
        // pulley / crank collar on the pole
        translate([0, 0, 44]) cylinder(h = 3, r1 = POLE / 2, r2 = POLE / 2 + 1);
        translate([0, 0, 47]) cylinder(h = 1.5, r = POLE / 2 + 1);
        translate([0, 0, 48.5]) cylinder(h = 1, r1 = POLE / 2 + 1, r2 = POLE / 2);
    }
}

figure() model();
