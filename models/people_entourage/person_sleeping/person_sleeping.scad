include <../../../lib/figure.scad>
include <../../../lib/people.scad>
include <../../../lib/people_p2.scad>
// @name: Sleeping Person
// @scales: 50 100

// Stylized, faceless adult asleep on the back, hands folded on the belly,
// legs straight and toes up. No base: the back is cut flat so it lies on a
// bed (or a floor) and prints flat on that face, no supports. Head toward
// +y, 70 in long. On the repo's queen bed it lies with the head on a
// pillow and the heels on the duvet.

C = [0, 0, 4.0];              // hip-joint centre: the pelvis rests on z = 0
PP = -90; CP = -90; HP = -90; // flat on the back

module foot_up(ankle, s) {
    seg(ankle + [s * 0.15, -1.0, -0.2], ankle + [s * 0.9, -1.6, 4.6], 1.9, 1.6);
}

module body() {
    lt_torso(C, PP, CP, HP, DETAILED);
    // Legs straight, a little apart, resting on the calves and heels.
    for (s = [-1, 1]) {
        hip = [s * 3.4, 0, 3.6];
        knee = [s * 3.9, -16.5, 3.0];
        ank = [s * 4.3, -31.5, 2.3];
        seg(hip, knee, 3.2, 2.8);
        seg(knee, ank, 2.8, 2.2);
        foot_up(ank, s);
    }
    // Upper arms along the sides, forearms folded over the belly.
    for (s = [-1, 1]) {
        sh = lt_shoulder(s, C, PP, CP);
        el = [s * 10.2, 8.5, 2.3];
        hand = [s * 1.8, 7.5 + s * 1.2, 7.4];
        if (DETAILED) p_arm(sh, el, hand);
        else { seg(sh, el, 2.4, 2.2); seg(el, hand, 2.2, 2.0); }
    }
}

module model() { lie_flat() body(); }

figure() model();
