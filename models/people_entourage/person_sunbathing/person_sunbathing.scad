include <../../../lib/figure.scad>
include <../../../lib/people.scad>
include <../../../lib/people_p2.scad>
// @name: Person Sunbathing (Reading)
// @scales: 50 100

// Stylized, faceless adult sunbathing on the stomach, propped up on the
// elbows with the chin in the hands, reading an open book on the ground;
// the left lower leg is kicked up. No base: the front is cut flat and it
// prints lying flat with no supports. The chest rises at 45° (its
// underside prints like a 45° wall), the upper arms come down to the
// elbows within 45° of vertical, the forearms rise steeper than 45° to the
// chin, and the chin rests on the hands, so nothing overhangs. Faces -y.

C = [0, 0, 4.0];               // hip-joint centre
PP = 82;                       // pelvis almost flat on the front
CP = 45;                       // chest propped up at 45°
HP = 75;                       // head bowed toward the book
TURN = 100;

HEAD  = lt_head(C, PP, CP, HP);
HANDS = [0, HEAD[1] + 0.6, HEAD[2] - 5.6];
EL    = [7.0, lt_shoulder(1, C, PP, CP)[1] - 4.8, 2.2];   // right elbow
BOOK  = [0, EL[1] - 5.8];      // open book on the ground, under the chin
                               // and touching both elbows

module book() {
    // Two pages open in a shallow V, spine along y.
    pw = 5.2;  pl = 8;  t = mf(1.0);
    for (s = [-1, 1])
        translate([BOOK[0] + (s > 0 ? 0 : -pw), BOOK[1] - pl / 2, 0])
            cbox([pw, pl, t + (DETAILED ? 0.4 : 0)], c = 0.4);
    if (DETAILED) translate([BOOK[0] - 0.6, BOOK[1] - pl / 2, 0]) cbox([1.2, pl, t], c = 0.3);
}

module body() {
    lt_torso(C, PP, CP, HP, DETAILED);
    // Right leg straight back on the ground, toes pointing back.
    seg([3.4, 0, 3.6], [3.9, 16.5, 3.0], 3.2, 2.8);
    seg([3.9, 16.5, 3.0], [4.2, 31.5, 2.4], 2.8, 2.2);
    seg([4.3, 32.2, 2.6], [4.6, 36.3, 2.0], 1.9, 1.6);
    // Left lower leg kicked up toward the back, steeper than 45°.
    kn = [-3.9, 16.5, 3.0];
    an = kn + [-0.3, -4.6, 16.4];
    seg([-3.4, 0, 3.6], kn, 3.2, 2.8);
    seg(kn, an, 2.8, 2.2);
    seg(an + [0, 0.2, 0.8], an + [-0.3, 1.6, 4.6], 1.9, 1.6);   // foot, sole up
    // Arms: elbows on the ground, chin in the hands.
    for (s = [-1, 1]) {
        sh = lt_shoulder(s, C, PP, CP);
        el = p2m(EL, s);
        hand = HANDS + [s * 1.8, 0, 0];
        if (DETAILED) p_arm(sh, el, hand);
        else { seg(sh, el, 2.4, 2.2); seg(el, hand, 2.2, 2.0); }
    }
    hull() for (s = [-1, 1]) translate(HANDS + [s * 1.6, 0, 0]) sphere(r = 2.0);
}

// Turned so the standard preview view sees the pose from the side.
module model() rotate(TURN) {
    lie_flat() body();
    book();
}

figure() model();
