include <../../../lib/figure.scad>
include <../../../lib/people.scad>
include <../../../lib/people_p1.scad>
// @name: Person on Phone
// @scales: 50 100

// Stylized, faceless adult (5'9") standing and looking down at a phone held
// in both hands at chest height, facing -y. The head tips forward on the
// neck; elbows stay at the sides and the forearms rise toward the phone.
// Printing: the phone leans out only 40° from upright and stands on the
// hands; a 45° fill under the forearms and hands runs back into the chest;
// the head overhangs no more than the standard head does.

HEAD_TIP = 28;                                  // head bow, deg
NECK = [0, -0.4, NECK_Z];
HEAD = NECK + [0, -sin(HEAD_TIP), cos(HEAD_TIP)] * 10.4;

function el(s)   = [s * 8.9, -1.6, 42.0];
function hand(s) = [s * 2.3, -7.6, 46.0];

PH = [3.4, 0.9, 6.6];                           // phone (w, t, h)
PH_TILT = 40;                                   // screen tilted up toward the face
                                                // (its back stays 50° from flat)

module phone() {
    translate([0, -8.0, 46.0]) rotate([PH_TILT, 0, 0])
        translate([-PH[0] / 2, -PH[1] / 2, 0]) cbox(PH, bottom = false);
}

module hands() {
    for (s = [-1, 1]) seg(lerp(el(s), hand(s), 0.35), hand(s), 2.0, 1.8);
}

module arms(detailed) {
    for (s = [-1, 1])
        if (detailed) p_arm(shoulder_pt(s), el(s), hand(s));
        else a_arm(shoulder_pt(s), el(s), hand(s));
    fill45([0, 5, -5]) hands();
    phone();
}

module person() {
    if (DETAILED) {
        for (s = [-1, 1]) p_leg_straight(hip_pt(s), ankle_pt(s));
        p_pelvis([0, 0, 34]);
        p_chest([0, 0, WAIST_Z], lean = 4);
        p_head(NECK, HEAD);
    } else {
        p_capsule([0, 0, 0], [0, 0, 50], 6.5, 8.5);
        seg(NECK, lerp(NECK, HEAD, 0.6), max(2.3, mf(0) / 2), max(2.3, mf(0) / 2));
        translate(HEAD + [0, 0, 0.4]) sphere(r = 5);
    }
    arms(DETAILED);
}

module model() {
    on_base() rotate(-35) person();
}

figure() model();
