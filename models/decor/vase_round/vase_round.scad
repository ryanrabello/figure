include <../../../lib/figure.scad>
// @name: Vase (Round)
// @scales: 50

// Round bud vase, 7 tall and 6.8 across: a solid revolved profile (no
// hollow). The ball-shaped body is hulled down to a wide foot, so its
// underside is a cone no steeper than 45°; a short neck and flared lip sit
// on top, with a shallow dimple for the mouth. Real-world inches.

R      = 3.4;                 // body radius
ZC     = 3.0;                 // body centre height
FOOT_R = 2.1;                 // >= R * sqrt(2) - ZC keeps the cone <= 45°
NECK_R = 1.5;
LIP_R  = 1.85;
H      = 7.0;
DIMPLE = 0.5;

module profile() {
    hull() {
        intersection() {
            translate([0, ZC]) circle(r = R, $fn = 96);
            square([R + 1, ZC + R + 1]);         // x >= 0, z >= 0
        }
        square([FOOT_R, 0.01]);
    }
    // Neck and lip: straight up, then out at less than 45° to the rim.
    polygon([[0, ZC], [NECK_R, ZC], [NECK_R, H - 0.45], [LIP_R, H],
             [LIP_R - 0.4, H], [0, H - DIMPLE]]);
}

module model() {
    rotate_extrude($fn = 96) profile();
}

assert(FOOT_R >= R * sqrt(2) - ZC, "foot too narrow for a 45° underside");
figure() model();
