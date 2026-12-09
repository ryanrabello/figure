include <../../../lib/figure.scad>
include <../../../lib/people.scad>
// @name: Elderly Person with Cane
// @scales: 50 100

// Stylized, faceless older adult, slightly stooped, leaning on a cane in
// the right hand, facing -y. The cane runs straight down to the base disc
// (never thinner than 0.8 mm printed), so it also holds up the hand.

LEAN  = 14;           // forward bend of the upper body at the waist, deg
NECK  = 20;           // forward tilt of the neck and head, deg
HIP_Z = 33;           // knees slightly bent, so the hips sit lower
W     = [0, 0, HIP_Z + 7.5];               // waist pivot
CANE_TIP  = [9.5, -10, -0.5];
CANE_R    = max(0.5, mf(0) / 2);

function bent(p) = rot_x(p, LEAN, W);
SH = [for (s = [-1, 1]) bent([s * 8.2, 0, HIP_Z + 20])];   // shoulders
NB = bent([0, 0, HIP_Z + 20]);                            // neck base
HEAD_C = NB + [0, -sin(NECK), cos(NECK)] * 10.2;
HAND_R = [CANE_TIP[0], CANE_TIP[1] + 0.2, HIP_Z - 1];      // right hand on cane

module person_detailed() {
    for (s = [-1, 1]) {
        hip = [s * 3.4, 0, HIP_Z];
        ank = [s * 3.6, 0.5, 3];
        p_leg(hip, lerp(hip, ank, 0.5) + [0, -1.2, 0], ank);
    }
    p_pelvis([0, 0, HIP_Z]);
    p_chest(W, lean = LEAN);
    // Left arm hangs, hand tucked against the hip.
    lh = SH[0] + [-0.3, 1.0, -21];
    p_arm(SH[0], lerp(SH[0], lh, 0.5), lh);
    p_tuck(lh, [-5.8, -0.5, HIP_Z - 5]);
    // Right arm reaches forward to the cane.
    p_arm(SH[1], lerp(SH[1], HAND_R, 0.5) + [0.6, 0.6, 0], HAND_R);
    p_head(NB, HEAD_C);
}

module person_abstract() {
    // Leaning capsule body.
    hull() {
        translate([0, 0, -0.5]) cylinder(h = 1.5, r = 6.5);
        translate(bent([0, 0, 50])) sphere(r = 8.5);
    }
    seg(NB, HEAD_C, max(2.3, mf(0) / 2), max(2.3, mf(0) / 2));
    translate(HEAD_C + [0, -0.5, 0.5]) sphere(r = 5);
    seg(SH[1] + [-1.5, 0, -2], HAND_R, 2.2, 1.8);
}

module model() {
    // Turned on the disc so the stoop reads in the standard preview view.
    on_base() rotate(-40) translate([-1.5, 3.5, 0]) {
        if (DETAILED) person_detailed(); else person_abstract();
        // Cane: straight shaft from the base to just above the hand.
        seg(CANE_TIP, HAND_R + [0, 0, 2.5], CANE_R, CANE_R);
    }
}

figure() model();
