include <../../../lib/figure.scad>
include <../../../lib/people.scad>
include <../../../lib/people_p3.scad>
// @name: Person Doing Bicep Curls
// @scales: 50 100

// Stylized, faceless adult (5'9") standing with a dumbbell in each hand:
// the right arm curled up to the shoulder, the left hanging at the side.
// Goes with the gym equipment set.
//
// Printing: the curling elbow is tucked against the waist (so it is not
// an island) and the forearm rises steeply to the hand. The dumbbell heads
// grow out of the fist on 45° cone hubs; the hanging hand is tucked into
// the thigh like the standing person's.

DB_R = 2.5;                    // dumbbell head radius, in
BAR_R  = max(0.7, mf(0) / 2);

module dumbbell(c, rotz = 0) {
    translate(c) rotate(rotz) for (s = [-1, 1])
        p3_cone_plate([s * 1.7, 0, 0], DB_R, 0.8, BAR_R, s, t = 1.6);
}

CURL_EL   = [7.6, -0.4, 42.5];
CURL_HAND = [8.4, -6.8, 51];
HANG_HAND = [-8.6, -0.6, 32];

module person(detailed) {
    hc = [0, 0, 34];
    for (s = [-1, 1]) p3_leg(hip_pt(s), lerp(hip_pt(s), ankle_pt(s), 0.5), ankle_pt(s), detailed);
    if (detailed) p3_trunk(hc); else p3_trunk_abstract(hc);
    // Right arm: curled.
    p3_arm(shoulder_pt(1), CURL_EL, CURL_HAND, detailed);
    p_tuck(CURL_EL, [5.2, -0.2, 39]);
    translate(CURL_HAND) sphere(r = 2.0);
    // Left arm: hanging, hand tucked against the thigh.
    sh = shoulder_pt(-1);
    p3_arm(sh, lerp(sh, HANG_HAND, 0.5), HANG_HAND, detailed);
    translate(HANG_HAND) sphere(r = 2.0);
    p_tuck(HANG_HAND, [-6.0, -0.5, 28.5]);
}

module model() {
    p3_on_base() rotate(-25) {
        person(DETAILED);
        dumbbell(CURL_HAND);                // held across, heads left/right
        dumbbell(HANG_HAND, 90);            // neutral grip, heads fore/aft
    }
}

figure() model();
