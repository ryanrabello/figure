include <../../../lib/figure.scad>
// @name: Deciduous Tree

// Deciduous tree, about 25 ft tall with an 18 ft canopy. Real-world inches.
// Every canopy lobe is hulled down to a disc on the trunk, so the canopy
// underside is a cone no steeper than 45° and prints without supports.

H       = 300;                    // overall height, in (25 ft)
CANOPY  = 216;                    // canopy diameter, in (18 ft)
TRUNK_D = max(14, mf(0));         // trunk diameter, in
BASE_T  = mf(0);                  // base disc thickness (0.8 mm printed)
BASE_D  = max(108, mm2in(8));     // base disc diameter, in (wide, for stability)

// Canopy lobes: [x, y, z, r]. Detailed: a cluster; abstract: one ball.
LOBES = DETAILED ? concat(
    [[0, 0, 196, 80]],                                       // core
    [for (i = [0:5]) let(a = i * 60 + 15)
        [52 * cos(a), 52 * sin(a), 196 + (i % 2) * 14, 56]], // ring
    [for (i = [0:2]) let(a = i * 120 + 45)
        [30 * cos(a), 30 * sin(a), 246, 52]]                 // crown
  ) : [[0, 0, 204, 96]];

// Height on the trunk where a lobe's 45° cone starts: the lobe sits above
// the 45° line from the trunk edge (with a 10% margin).
r0 = TRUNK_D / 2;
function cone_z(l) = l[2] - (norm([l[0], l[1]]) - r0) - l[3] * sqrt(2) * 1.1;
Z0 = min([for (l = LOBES) cone_z(l)]);

module canopy() {
    for (l = LOBES)
        hull() {
            translate([l[0], l[1], l[2]]) sphere(r = l[3]);
            translate([0, 0, Z0]) cylinder(h = 0.01, r = r0);
        }
}

module model() {
    ccyl(h = BASE_T, d = BASE_D, bottom = false);
    // Trunk with a slight root flare (45°) into the base.
    // (Starts slightly inside the disc so the union is clean.)
    translate([0, 0, BASE_T - 0.5]) {
        cylinder(h = Z0 + 1.5, r = r0);
        cylinder(h = r0 * 0.5 + 0.5, r1 = r0 * 1.5 + 0.5, r2 = r0);
    }
    translate([0, 0, BASE_T]) intersection() {
        canopy();
        translate([-CANOPY, -CANOPY, 0]) cube([2 * CANOPY, 2 * CANOPY, H]);
    }
}

echo(str("tree: cone starts at z = ", Z0, " in"));
figure() model();
