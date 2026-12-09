include <../../../lib/figure.scad>
include <../../../lib/people.scad>
include <../../../lib/people_p1.scad>
// @name: Running Person
// @scales: 50 100

// Stylized, faceless adult (5'9") running, facing -y: leaning forward, the
// right foot planted under a bent knee, the left leg kicked up behind, and
// the arms pumping (left forward with the forearm up, right swung back).
// Printing: every limb part rises at 45° or more from the joint below it.
// The trailing knee is the one low point in the air, so a slim, slightly
// tapered support web (a stalk) runs from it down to the disc; the forward
// elbow and the back hand tuck into the body at about 47°-49°.

LEAN = 12;                         // torso forward lean, deg
HC   = [0, 0, 31];                 // hip-joint centre (hips drop in a run)
function lean(p) = rot_x(p, LEAN, HC);

W    = lean([0, 0, 38.5]);         // waist
NECK = lean([0, 0, 52]);
HEAD = NECK + [0, -sin(LEAN), cos(LEAN)] * 10.4;
function sh(s) = lean([s * 8.4, 0, 52]);

// Legs: right planted forward, left kicked up behind.
R_HIP = [3.4, 0, 31];   R_KNEE = [3.6, -6.0, 17.5];  R_ANK = [3.6, -2.0, 3];
L_HIP = [-3.4, 0.5, 31]; L_KNEE = [-3.6, 7.5, 15.0]; L_ANK = [-3.6, 14.0, 25.0];
L_TOE = L_ANK + [0, 2.4, 3.4];     // foot points back and up (55°)

// Arms: left forward (forearm up), right swung back.
L_EL = [-9.0, -6.5, 42.5];  L_HAND = [-6.8, -13.5, 50.5];
R_EL = [9.0, 2.5, 43.0];    R_HAND = [8.8, 6.0, 37.0];

module legs(k) {
    seg(R_HIP, R_KNEE, 3.2 * k, 2.7 * k);
    seg(R_KNEE, R_ANK, 2.7 * k, 2.2 * k);
    p_foot(R_ANK);
    seg(L_HIP, L_KNEE, 3.2 * k, 2.7 * k);
    seg(L_KNEE, L_ANK, 2.7 * k, 2.2 * k);
    seg(L_ANK, L_TOE, 1.9, 1.6);
    // Support web: a slim stalk from the trailing knee down to the disc.
    seg(L_KNEE, [L_KNEE[0], L_KNEE[1] - 1.0, -0.5], 1.3, 1.7);
}

module arms(detailed) {
    if (detailed) {
        p_arm(sh(-1), L_EL, L_HAND);
        p_arm(sh(1), R_EL, R_HAND);
    } else {
        a_arm(sh(-1), L_EL, L_HAND);
        a_arm(sh(1), R_EL, R_HAND);
    }
    p_tuck(L_EL, [-6.0, -3.0, 37.5]);       // forward elbow into the waist
    p_tuck(R_HAND, [5.5, 2.5, 31.5]);       // back hand into the hip
}

// Pelvis with a shallower seat than p_pelvis(): the thighs swing fore and
// aft in a run, so a deep pelvis would hang its underside between them.
module pelvis() {
    hull() for (s = [-1, 1]) {
        translate(HC + [s * 4.2, 0, 3]) sphere(r = 4.0);
        translate(HC + [s * 3.4, 0.2, -1.5]) sphere(r = 3.2);
    }
}

module person_detailed() {
    legs(1);
    pelvis();
    p_chest(W, lean = LEAN);
    p_head(NECK, HEAD);
    arms(true);
}

module person_abstract() {
    legs(1.1);
    hull() {
        translate(HC + [0, 0, 1]) sphere(r = 6);
        translate(lean([0, 0, 48])) sphere(r = 8.2);
    }
    seg(NECK, lerp(NECK, HEAD, 0.6), max(2.3, mf(0) / 2), max(2.3, mf(0) / 2));
    translate(HEAD + [0, 0, 0.4]) sphere(r = 5);
    arms(false);
}

RUN_BASE_D = 30;

module model() {
    // Turned on the disc so the stride reads in the standard preview view;
    // shifted forward to centre the stride on the disc.
    on_base(RUN_BASE_D) rotate(125) translate([0, -4, 0])
        if (DETAILED) person_detailed(); else person_abstract();
}

figure() model();
