include <../../../lib/figure.scad>
// @name: Drum Cluster

// Three 55-gallon steel drums (22.5 in x 34.5 in) standing in a tight
// triangle, plus a fourth drum lying on its side across the tops of the
// front two. Printability: the lying drum's underside is hulled down to a
// flat 45° keel (hidden between the drums) that rests on the two lids, so
// only a ~3 in gap between the lids is bridged.
DD = 22.5;  DH = 34.5;
R  = DD / 2;
SP = DD - 0.4;            // centre spacing (drums just touch)
HP = DETAILED ? 0.6 : 0;  // rolling hoop proud
RB = R - HP;              // shell radius
RIM = mf(1.25);
LR  = DETAILED ? 0.8 : 0; // lid recess depth

// Standing drum, origin at the bottom centre.
module drum(h = DH) {
    difference() {
        ccyl(h = h, r = RB);
        if (LR > 0) translate([0, 0, h - LR]) cylinder(h = LR + 1, r = RB - RIM);
    }
    if (DETAILED) for (p = [[0.55, 0], [-0.55, 0.25]])
        translate([p[0] * (RB - RIM), p[1] * (RB - RIM), h - LR - 0.01])
            ccyl(h = 0.6, d = 2.2, c = 0.2);
    if (HP > 0) for (z = [h / 3, 2 * h / 3])
        translate([0, 0, z - 1]) ccyl(h = 2, r = RB + HP, c = HP + 0.15);
}

// Lying drum, axis along x, centred on the origin's axis line; keel flat
// at local z = -R - drop.
module lying(drop) {
    rotate([0, 90, 0]) translate([0, 0, -DH / 2]) drum();
    // keel: lower part of the shell hulled to a flat strip with 45° flanks
    hull() {
        intersection() {
            rotate([0, 90, 0]) translate([0, 0, -DH / 2 + 1]) cylinder(h = DH - 2, r = RB);
            translate([-DH, -R, -R - 1]) cube([2 * DH, 2 * R, R * 0.3 + 1]);
        }
        w = 0.414 * RB;
        translate([-DH / 2 + 1, -w, -R - drop]) cube([DH - 2, 2 * w, 0.01]);
    }
}

module model() {
    // front pair along x, third drum behind the joint
    A = [0, 0];  Bp = [SP, 0];  C = [SP / 2, SP * sin(60)];
    for (p = [A, Bp, C]) translate([p[0], p[1], 0]) drum();
    // lying drum: axis along x over the front pair, keel down in the lids
    translate([SP / 2, 0, DH - LR + R]) lying(0.3);
}

figure() model();
