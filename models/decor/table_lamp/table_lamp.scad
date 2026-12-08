include <../../../lib/figure.scad>
// @name: Table Lamp
// @scales: 50

// Table lamp, 18 tall: a round foot, a ceramic urn body, a short neck and a
// drum-ish shade. The shade is a solid frustum widening upward (about 23°
// from vertical), and a 45° cone joins its underside to the neck, so the
// whole lamp prints upright without supports. Real-world inches.

H       = 18;
FOOT_R  = 3.0;   FOOT_H = 0.8;
BODY_R  = 2.8;   BODY_Z = 4.0;     // urn ball radius and centre height
NECK_R  = mf(1.6) / 2;
SH_Z0   = 11;                       // shade bottom
SH_R0   = 4.0;   SH_R1 = 6.5;       // shade bottom / top radius
CONE_Z0 = SH_Z0 - (SH_R0 - NECK_R); // 45° cone start

module model() {
    fn = 64;
    // Foot.
    ccyl(h = FOOT_H, r = FOOT_R, $fn = fn);
    // Urn body: ball hulled to a foot-sized ring, underside <= 45°.
    hull() {
        intersection() {
            translate([0, 0, BODY_Z]) sphere(r = BODY_R, $fn = fn);
            translate([-10, -10, 0]) cube([20, 20, BODY_Z + 10]);
        }
        cylinder(h = FOOT_H, r = BODY_R * sqrt(2) - BODY_Z + FOOT_H + 0.3, $fn = fn);
        // Taper into the neck.
        cylinder(h = BODY_Z + BODY_R + 1.2, r = NECK_R + 0.4, $fn = fn);
    }
    // Neck up to the shade cone.
    cylinder(h = CONE_Z0 + 0.1, r = NECK_R, $fn = fn);
    // 45° cone under the shade.
    translate([0, 0, CONE_Z0])
        cylinder(h = SH_Z0 - CONE_Z0 + 0.01, r1 = NECK_R, r2 = SH_R0, $fn = fn);
    // Shade: frustum widening upward, with a shallow open-top dish.
    difference() {
        translate([0, 0, SH_Z0])
            cylinder(h = H - SH_Z0, r1 = SH_R0, r2 = SH_R1, $fn = fn);
        if (DETAILED)
            translate([0, 0, H - 0.8])
                cylinder(h = 1, r = SH_R1 - mf(0.6) - 0.3, $fn = fn);
    }
    // Finial in the dish.
    if (DETAILED)
        translate([0, 0, H - 0.9]) ccyl(h = 0.9, r = mf(1.2) / 2 + 0.2, $fn = fn);
}

figure() model();
