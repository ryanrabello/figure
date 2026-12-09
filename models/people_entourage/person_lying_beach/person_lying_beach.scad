include <../../../lib/figure.scad>
include <../../../lib/people.scad>
include <../../../lib/people_p2.scad>
// @name: Person Relaxing (Lying)
// @scales: 50 100

// Stylized, faceless adult relaxing at the beach: lying on the back with
// both hands clasped behind the head, elbows out, and the right knee up.
// No base: the back is cut flat and it prints lying flat. The raised thigh
// and shin both rise at 45° or steeper, so the arch under the knee prints
// without supports, and the head rests on the clasped hands.

C = [0, 0, 4.0];
PP = -90; CP = -90;
HP = -72;                      // head lifted a little by the hands

HEAD = lt_head(C, PP, CP, HP);
KNEE_UP = [4.4, -16.5 * cos(52), 3.2 + 16.5 * sin(52)];
ANK_UP  = [4.6, KNEE_UP[1] - 11.4, 4.4];   // shin drops at about 48°

module foot_up(ankle, s) {
    seg(ankle + [s * 0.15, -1.0, -0.2], ankle + [s * 0.9, -1.6, 4.6], 1.9, 1.6);
}

module body() {
    lt_torso(C, PP, CP, HP, DETAILED);
    // Left leg straight.
    seg([-3.4, 0, 3.6], [-3.9, -16.5, 3.0], 3.2, 2.8);
    seg([-3.9, -16.5, 3.0], [-4.3, -31.5, 2.3], 2.8, 2.2);
    foot_up([-4.3, -31.5, 2.3], -1);
    // Right knee up, foot flat on the ground.
    seg([3.4, 0, 3.6], KNEE_UP, 3.2, 2.8);
    seg(KNEE_UP, ANK_UP, 2.8, 2.2);
    p_foot(ANK_UP);
    // Hands clasped behind the head, elbows out on the ground.
    hands = [HEAD[0], HEAD[1] + 2.2, 2.4];
    for (s = [-1, 1]) {
        sh = lt_shoulder(s, C, PP, CP);
        el = [s * 14.5, sh[1] + 7.5, 2.2];
        if (DETAILED) p_arm(sh, el, hands + [s * 1.2, 0, 0]);
        else { seg(sh, el, 2.4, 2.2); seg(el, hands, 2.2, 2.0); }
    }
    hull() for (s = [-1, 1]) translate(hands + [s * 1.4, 0, 0]) sphere(r = 2.0);
}

module model() { lie_flat() body(); }

figure() model();
