include <../../../lib/figure.scad>
// @name: Floor Lamp
// @scales: 50

// Floor lamp, 60 tall: a weighted base disc, a slim pole and a shade. The
// shade is a solid frustum widening upward; a 45° cone joins its underside
// to the pole, so it prints upright without supports. Real-world inches.

H       = 60;
BASE_R  = 6;    BASE_H = 1.5;
POLE_R  = max(1.0, mf(1.6)) / 2 + 0.2;   // >= 0.8 mm printed, a touch more
SH_H    = 10;
SH_R0   = 4.5;  SH_R1 = 7.5;
SH_Z0   = H - SH_H;
CONE_Z0 = SH_Z0 - (SH_R0 - POLE_R);

module model() {
    fn = 64;
    // Base disc with a domed 45° collar around the pole.
    ccyl(h = BASE_H, r = BASE_R, $fn = fn);
    cylinder(h = BASE_H + 1.5, r1 = POLE_R + 2, r2 = POLE_R + 0.5, $fn = fn);
    // Pole.
    cylinder(h = CONE_Z0 + 0.1, r = POLE_R, $fn = fn);
    // Small switch collar part way up (DETAILED).
    if (DETAILED)
        translate([0, 0, 34]) hull() {
            cylinder(h = 2, r = POLE_R, $fn = fn);
            translate([0, 0, 0.5]) cylinder(h = 1, r = POLE_R + 0.5, $fn = fn);
        }
    // 45° cone under the shade.
    translate([0, 0, CONE_Z0])
        cylinder(h = SH_Z0 - CONE_Z0 + 0.01, r1 = POLE_R, r2 = SH_R0, $fn = fn);
    // Shade with a shallow open-top dish.
    difference() {
        translate([0, 0, SH_Z0])
            cylinder(h = SH_H, r1 = SH_R0, r2 = SH_R1, $fn = fn);
        if (DETAILED)
            translate([0, 0, H - 1])
                cylinder(h = 2, r = SH_R1 - mf(0.6) - 0.3, $fn = fn);
    }
}

figure() model();
