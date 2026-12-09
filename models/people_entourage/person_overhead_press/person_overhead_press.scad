include <../../../lib/figure.scad>
include <../../../lib/people.scad>
include <../../../lib/people_p3.scad>
// @name: Person Overhead Press
// @scales: 50 100

// Stylized, faceless adult (5'9") with a barbell pressed overhead, arms
// straight up, feet planted. Goes with the gym equipment set.
//
// Printing: the arms are straight columns that hold the bar; the bar
// between the hands is a short bridge. The plates are kept small (25 lb)
// and each grows from the bar on a 45° cone hub just outside the hand, so
// nothing hangs as an island.

GRIP_X = 11.5;                   // hands a little wider than the shoulders
BAR_R  = max(0.7, mf(0) / 2);
PLATE_R = 5.6;
PLATE_X = 13.4;                  // cone hub apex (just outside the fist)
SH_Z   = 54;
BAR_Z  = SH_Z + sqrt(21.8 * 21.8 - pow(GRIP_X - 8.4, 2));
BAR_Y  = 0.3;

module person(detailed) {
    hc = [0, 0, 34];
    for (s = [-1, 1]) {
        ank = [s * 5.0, 0, 3];
        p3_leg(hip_pt(s), lerp(hip_pt(s), ank, 0.5), ank, detailed);
    }
    if (detailed) p3_trunk(hc); else p3_trunk_abstract(hc);
    for (s = [-1, 1]) {
        sh = shoulder_pt(s);
        hand = [s * GRIP_X, BAR_Y, BAR_Z];
        p3_arm(sh + [0, 0, 1], lerp(sh, hand, 0.5) + [s * 0.6, 0.3, 0], hand, detailed);
        translate(hand) sphere(r = 2.0);
    }
}

module barbell() {
    rotate([0, 90, 0]) translate([-BAR_Z, BAR_Y, -PLATE_X - 0.1])
        cylinder(h = 2 * PLATE_X + 0.2, r = BAR_R);
    for (s = [-1, 1]) {
        p3_cone_plate([s * PLATE_X, BAR_Y, BAR_Z], PLATE_R, 0.8, BAR_R, s, t = 1.2);
        xo = s * (PLATE_X + PLATE_R - BAR_R + 1.2 + 0.8);
        translate([xo - s * 0.2, BAR_Y, BAR_Z]) rotate([0, s * 90, 0])
            cylinder(h = 1.2, r1 = 2.0, r2 = 0.9);
    }
}

module model() {
    p3_on_base(24) rotate(-20) {
        person(DETAILED);
        barbell();
    }
}

figure() model();
