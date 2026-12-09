include <../../../lib/figure.scad>
include <../../../lib/people.scad>
// @name: Adult & Toddler Holding Hands
// @scales: 50 100

// Stylized, faceless adult (5'9") holding hands with a toddler (about
// 3 ft) beside them, both facing -y, on one shared base. The toddler's arm
// reaches up at 50° and the adult's hangs down and out to meet it, so the
// joined arms print without supports (both stay steeper than 45°).

KT    = 0.5;          // toddler body scale against the adult
HT    = 3.6;          // toddler head radius (about 1/5 of its height)
T_ARM = 50;           // toddler arm angle above horizontal

// Toddler's raised (left) arm: shoulder and hand, relative to its centre.
T_SH   = shoulder_pt(-1) * KT;
T_LEN  = norm(hand_pt(-1) - shoulder_pt(-1)) * KT;
T_HAND = T_SH + [-cos(T_ARM), 0, sin(T_ARM)] * T_LEN + [0, -1, 0];

// Adult's right arm hangs at angle A from vertical to reach that height.
A_LEN  = norm(hand_pt(1) - shoulder_pt(1));
A_ANG  = acos((shoulder_pt(1)[2] - T_HAND[2]) / A_LEN);
A_HAND = shoulder_pt(1) + [sin(A_ANG) * A_LEN, -1, -cos(A_ANG) * A_LEN];

// Centres: adult at XA; toddler placed so the hands meet.
XA = -13;
XT = XA + A_HAND[0] - T_HAND[0];

module adult(detailed) {
    sh = shoulder_pt(1);
    if (detailed) {
        standing_body(arms = [true, false]);
        p_arm(sh, lerp(sh, A_HAND, 0.5), A_HAND);
    } else {
        adult_abstract();
        seg(sh + [-1, 0, 0], A_HAND, 2.2, 1.8);
    }
}

module toddler(detailed) {
    if (detailed) {
        standing_body(KT, HT, arms = [false, true], legs = 1.2);
        p_arm(T_SH, lerp(T_SH, T_HAND, 0.5), T_HAND, KT);
    } else {
        p_capsule([0, 0, 0], [0, 0, 50 * KT], 6.5 * KT, 8.5 * KT);
        translate([0, 0, NECK_Z * KT])
            cylinder(h = 8 * KT, r = max(2.3 * KT, mf(0) / 2));
        translate([0, 0, head_z(KT, HT)]) sphere(r = HT);
        seg(T_SH + [1, 0, 0], T_HAND, 2.2 * KT, 1.8 * KT);
    }
}

// Shared base: two discs joined into a rounded slot under both people.
module shared_base() {
    hull() {
        translate([XA, 0, 0]) ccyl(h = BASE_T, d = 20, bottom = false);
        translate([XT, 0, 0]) ccyl(h = BASE_T, d = 16, bottom = false);
    }
}

module model() {
    shared_base();
    intersection() {
        translate([0, 0, BASE_T]) {
            translate([XA, 0, 0]) adult(DETAILED);
            translate([XT, 0, 0]) toddler(DETAILED);
            // Clasped hands.
            translate([XA + A_HAND[0], A_HAND[1], A_HAND[2]])
                sphere(r = max(2.0, mf(0) / 2));
        }
        translate([-100, -100, 0]) cube([200, 200, 200]);
    }
}

figure() model();
