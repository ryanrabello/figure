include <../../../lib/figure.scad>
include <../../../lib/people.scad>
include <../../../lib/people_p3.scad>
// @name: Person Deadlifting
// @scales: 50 100

// Stylized, faceless adult (5'9") standing tall at the top of a deadlift,
// arms straight, gripping a loaded barbell across the front of the thighs.
// Goes with the gym equipment set.
//
// Printing: the bar rests against the thighs and the hands are tucked into
// them. At the top of the lift the plates hang off the floor, so each
// plate grows from the bar on a 45° cone hub (its inner face) instead of
// hanging as an island; the plates sit just outside the hands, a little
// closer in than on a real 7 ft bar.

BAR_Z  = 30;                     // bar height (hands)
BAR_Y  = -3.6;                   // in front of the thighs
GRIP_X = 9.4;                    // hands, either side of the thighs
BAR_R  = max(0.7, mf(0) / 2);
PLATE_R = 7.5;                   // 35 lb plate, 15 in across
PLATE_X = 11.6;                  // cone hub apex (just outside the fist)

module person(detailed) {
    hc = [0, 0, 34];
    for (s = [-1, 1]) p3_leg(hip_pt(s), lerp(hip_pt(s), ankle_pt(s), 0.5), ankle_pt(s), detailed);
    if (detailed) p3_trunk(hc); else p3_trunk_abstract(hc);
    for (s = [-1, 1]) {
        sh = shoulder_pt(s);
        hand = [s * GRIP_X, BAR_Y, BAR_Z];
        p3_arm(sh, lerp(sh, hand, 0.5) + [s * 0.4, 0, 0], hand, detailed);
        translate(hand) sphere(r = 2.0);
        p_tuck(hand, [s * 5.6, -1.2, BAR_Z - 3.5]);
    }
}

module barbell() {
    rotate([0, 90, 0]) translate([-BAR_Z, BAR_Y, -PLATE_X - 0.1])
        cylinder(h = 2 * PLATE_X + 0.2, r = BAR_R);
    for (s = [-1, 1]) {
        p3_cone_plate([s * PLATE_X, BAR_Y, BAR_Z], PLATE_R, 1.0, BAR_R, s, t = 1.4);
        // Sleeve end: a short 45° cap on the plate's outer face.
        xo = s * (PLATE_X + PLATE_R - BAR_R + 1.4 + 1.0);
        translate([xo - s * 0.2, BAR_Y, BAR_Z]) rotate([0, s * 90, 0])
            cylinder(h = 1.4, r1 = 2.4, r2 = 1.0);
    }
}

module model() {
    // Turned on the disc so the bar and plates read in the preview view.
    p3_on_base(24) rotate(-20) {
        person(DETAILED);
        barbell();
    }
}

figure() model();
