include <../../../lib/figure.scad>
// @name: Swing Set
// @scales: 50 100

// A-frame swing set with two swings on a thin base plate: 110 in top beam
// at 96 in, legs splayed to 72 in. Beam along x. Each swing is one flat
// panel (>= 0.8 mm) in the beam plane: two chain straps hanging from the
// beam to a seat that rests on the base plate. The beam bridges at most
// about 25 in between an A-frame and a swing.
L = 110;  H = 96;
SPREAD = 36;              // leg foot offset from the centre line (y)
LT = max(3, mf(1));       // leg / frame thickness
BEAM = max(4, mf(1));     // beam section
PLATE_T = mf(1);
SW = 18;                  // swing width
ST = mf(1);               // swing panel thickness (y)
STRAP = mf(1.5);          // chain strap width
SEAT = [SW + 2, 8, 2];

module cplate(t, k = 0.3) {   // convex (y, z) shape, thickness t along x
    hull() {
        translate([k, 0, 0]) rotate([90, 0, 90]) linear_extrude(t - 2 * k) children();
        rotate([90, 0, 90]) linear_extrude(t) offset(delta = -k) children();
    }
}

// A-frame: two splayed legs meeting under the beam.
module a_frame() {
    z0 = PLATE_T - 0.3;  zt = H - BEAM / 2;
    for (s = [-1, 1])
        cplate(LT) polygon([[s * SPREAD, z0], [s * (SPREAD - 4.5), z0], [0, zt], [s * 3, zt]]);
    // Ridge block under the beam.
    cplate(LT) polygon([[-4, zt - 4], [4, zt - 4], [4, zt + 0.3], [-4, zt + 0.3]]);
}

module swing(xc) {
    z0 = PLATE_T - 0.3;  zt = H - BEAM / 2;
    x0 = xc - SW / 2;
    difference() {
        translate([x0, -ST / 2, z0]) cbox([SW, ST, zt - z0 + 0.5], c = 0.4);
        // Opening between the straps, above the seat, with a 45° peak.
        w = SW - 2 * STRAP;
        translate([0, ST / 2 + 1, 0]) rotate([90, 0, 0]) linear_extrude(ST + 2)
            polygon([[x0 + STRAP, z0 + SEAT[2] + 2], [x0 + SW - STRAP, z0 + SEAT[2] + 2],
                     [x0 + SW - STRAP, zt - 4 - w / 2], [xc, zt - 4], [x0 + STRAP, zt - 4 - w / 2]]);
    }
    // Seat on the plate.
    translate([xc - SEAT[0] / 2, -SEAT[1] / 2, z0]) cbox([SEAT[0], SEAT[1], SEAT[2] + 0.3], c = 0.5, bottom = false);
}

module model() {
    translate([-2, -SPREAD - 3, 0]) cbox([L + 4, 2 * SPREAD + 6, PLATE_T], c = 0.5);
    for (x = [0, L - LT]) translate([x, 0, 0]) a_frame();
    translate([0, -BEAM / 2, H - BEAM]) cbox([L, BEAM, BEAM]);
    for (i = [1, 2]) swing(i * L / 3);
}

figure() model();
