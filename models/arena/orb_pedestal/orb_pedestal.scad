include <../../../lib/figure.scad>
// @name: Orb Pedestal
// @scales: 50 100

// Pickup orb on a pedestal, 30 in tall: a stepped octagonal base, an
// octagonal column with 45° buttress fins and V-groove rings, and a capital
// flaring out at 45° into a cup with a 45° cone seat. The 12 in orb sits in
// the cone, which touches it along its 45° latitude, so everything below
// that line is inside the cup and nothing overhangs.
OR = 6;                    // orb radius
OZ = 30 - OR;              // orb centre height (top at 30)
APEX = OZ - OR * sqrt(2);  // cone seat apex
RIM = OZ - 3.6;            // cup rim height (just above the tangent circle)

module oct(h, d, c = undef, bottom = true)
    rotate(22.5) ccyl(h = h, r = d / 2 / cos(22.5), c = c, bottom = bottom, $fn = 8);

module model() {
    oct(3, 24, bottom = false);                   // base step 1
    translate([0, 0, 2.9]) oct(3, 19);           // base step 2
    difference() {
        union() {
            translate([0, 0, 5.8]) oct(10.2, 10);    // column
            // capital: 45° flare from the column to a 16 in octagon
            translate([0, 0, 15.5]) rotate(22.5)
                cylinder(h = 3, r1 = 5 / cos(22.5), r2 = 8 / cos(22.5), $fn = 8);
            translate([0, 0, 18.4]) oct(RIM - 18.4, 16, bottom = false);
        }
        // cone seat: only the ring above the tangent circle is open, the
        // orb fills (and fuses with) the cup below it
        difference() {
            intersection() {
                translate([0, 0, APEX]) cylinder(h = RIM - APEX + 1, r1 = 0, r2 = RIM - APEX + 1, $fn = DETAILED ? 48 : 24);
                translate([0, 0, OZ - OR / sqrt(2) + 0.2]) cylinder(h = 10, r = 20);
            }
            translate([0, 0, OZ]) sphere(r = OR + 0.01, $fn = DETAILED ? 48 : 24);
        }
        // V-groove rings on the column (1:50)
        if (DETAILED) for (z = [9, 12]) translate([0, 0, z]) rotate(22.5)
            rotate_extrude($fn = 8) polygon([[(5 - 0.5) / cos(22.5), 0], [9, 4.2], [9, -4.2]]);
    }
    // buttress fins on the diagonals: 45° outer edge
    if (DETAILED) for (a = [45 : 90 : 315]) rotate(a)
        translate([4, -0.9, 5.8]) rotate([90, 0, 0]) translate([0, 0, -1.8])
            linear_extrude(1.8) polygon([[0, 0], [4.5, 0], [4.5, 0.6], [0, 5.1]]);
    // orb
    translate([0, 0, OZ]) sphere(r = OR, $fn = DETAILED ? 48 : 24);
}

figure() model();
