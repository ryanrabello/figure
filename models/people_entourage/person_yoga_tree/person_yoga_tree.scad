include <../../../lib/figure.scad>
include <../../../lib/people.scad>
include <../../../lib/people_p3.scad>
// @name: Person in Yoga Tree Pose
// @scales: 50 100

// Stylized, faceless adult (5'9") in tree pose: balanced on the left leg,
// the right foot pressed against the inside of the left knee with the
// right knee turned out, palms pressed together above the head. Goes with
// the gym equipment set.
//
// Printing: the bent leg is printed from the foot (which rests on the
// standing knee) up: its shin rises at 45° to the knee, and a thin web
// fills the triangle between the shin and the thigh so the thigh's
// underside never overhangs. The arms rise from the shoulders to the
// joined hands.

HIP_Z = 34;
STAND_ANK = [-2.2, 0, 3];                 // left leg, slightly under the body
B_HIP  = hip_pt(1);
B_KNEE = [11.6, -1.4, 29.5];              // right knee turned out
B_ANK  = [-0.2, -1.0, 21.5];              // right ankle at the left knee
B_TOE  = [-1.0, -2.4, 16.0];              // foot points down along the leg
HANDS  = [[0, -1.2, 75], [0, -1.2, 80]];  // palms together, bottom / top
EL     = [9.6, -0.8, 66];

module person(detailed) {
    hc = [0, 0, HIP_Z];
    // Standing leg.
    hl = hip_pt(-1);
    p3_leg(hl, lerp(hl, STAND_ANK, 0.5), STAND_ANK, detailed);
    // Bent leg: thigh, shin and a foot pointing down along the standing
    // leg; a thin web fills the triangle between thigh and shin.
    if (detailed) {
        seg(B_HIP, B_KNEE, 3.2, 2.7);
        seg(B_KNEE, B_ANK, 2.7, 2.2);
    } else {
        seg(B_HIP, B_KNEE, 3.4, 3.0);
        seg(B_KNEE, B_ANK, 3.0, 2.6);
    }
    seg(B_ANK, B_TOE, 2.0, 1.6);
    hull() for (p = [B_HIP + [-1.5, 0, -1], B_KNEE, B_ANK])
        translate(p) rotate([90, 0, 0]) cylinder(h = mf(0), r = 1.0, center = true);
    if (detailed) p3_trunk(hc); else p3_trunk_abstract(hc);
    // Arms up, elbows out, palms together above the head.
    for (s = [-1, 1]) {
        sh = shoulder_pt(s);
        p3_arm(sh, [s * EL[0], EL[1], EL[2]], HANDS[0] + [s * 1.2, 0, 0], detailed);
    }
    seg(HANDS[0], HANDS[1], 2.2, 1.6);
}

module model() {
    // Turned on the disc so the turned-out knee reads in the preview view.
    p3_on_base() rotate(-15) translate([-1, 0, 0]) person(DETAILED);
}

figure() model();
