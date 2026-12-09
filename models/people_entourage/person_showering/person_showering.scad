include <../../../lib/figure.scad>
include <../../../lib/people.scad>
include <../../../lib/people_p1.scad>
// @name: Person Caught in the Shower
// @scales: 50 100

// Stylized, faceless adult (5'9") caught mid-shower in a cheeky modesty
// pose, facing -y: hunched forward, head bowed, knees pressed together, one
// forearm across the chest and the other hand covering the groin. The same
// smooth, faceless body as every other figure: no anatomical detail. For
// bathroom and locker-room scenes.
// Printing: the forearm across the chest has a 45° fill back into the
// chest, the lower hand tucks at about 47° into the thighs, and the knees
// touch, so nothing starts in mid-air.

LEAN = 10;                                      // hunch, deg
W    = [0, 0, WAIST_Z];
function hunch(p) = rot_x(p, LEAN, W);
function sh(s) = hunch([s * 8.4, 0, 54]);
NECK = hunch([0, 0, NECK_Z]);
HEAD = NECK + [0, -sin(LEAN + 14), cos(LEAN + 14)] * 10.4;

// Knock-kneed legs.
function hip(s)  = [s * 3.4, 0, 34];
function knee(s) = [s * 2.0, -1.0, 18];
function ank(s)  = [s * 4.2, 0, 3];

// Right forearm across the chest; left hand down over the groin.
R_EL = [9.0, -3.8, 45.0];   R_HAND = [-2.6, -7.2, 50.6];
L_EL = [-9.4, -3.0, 42.0];  L_HAND = [-1.2, -6.2, 33.2];
L_DIR = (L_HAND - L_EL) / norm(L_HAND - L_EL);

module arms(detailed) {
    if (detailed) {
        p_arm(sh(1), R_EL, R_HAND);
        p_open_hand(R_EL, R_HAND);
        p_arm(sh(-1), L_EL, L_HAND);
        p_open_hand(L_EL, L_HAND);
    } else {
        a_arm(sh(1), R_EL, R_HAND);
        a_arm(sh(-1), L_EL, L_HAND);
    }
    fill45([0, 4, -4]) seg(lerp(R_EL, R_HAND, 0.3), R_HAND, 2.0, 1.9);
    // Lower hand's fingertips tuck back into the top of the thighs.
    p_tuck(L_HAND + L_DIR * 2.6, [0, -2.0, 27.0]);
}

module person_detailed() {
    for (s = [-1, 1]) p_leg(hip(s), knee(s), ank(s));
    p_pelvis([0, 0, 34]);
    p_chest(W, lean = LEAN);
    p_head(NECK, HEAD);
    arms(true);
}

module person_abstract() {
    for (s = [-1, 1]) p_leg(hip(s), knee(s), ank(s), 1.1);
    hull() {
        translate([0, 0, 35]) sphere(r = 6);
        translate(hunch([0, 0, 50])) sphere(r = 8.2);
    }
    seg(NECK, lerp(NECK, HEAD, 0.6), max(2.3, mf(0) / 2), max(2.3, mf(0) / 2));
    translate(HEAD + [0, 0, 0.4]) sphere(r = 5);
    arms(false);
}

module model() {
    on_base() rotate(35) if (DETAILED) person_detailed(); else person_abstract();
}

figure() model();
