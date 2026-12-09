include <../../../lib/figure.scad>
include <../../../lib/people.scad>
include <../../../lib/people_p1.scad>
// @name: Excited Person
// @scales: 50 100

// Stylized, faceless adult (5'9") celebrating with both arms thrown straight
// up in a Y, facing -y. The arms rise 62° above horizontal, so they grow
// straight out of the shoulders without supports; the open hands point on
// up along the arms.

UP  = 62;                                  // arm angle above horizontal
LEN = 21.5;                                // shoulder to wrist

function sh(s)   = shoulder_pt(s) + [-s * 0.6, 0, 0];
function hand(s) = sh(s) + [s * cos(UP), -0.4, sin(UP)] * LEN;

module person_detailed() {
    body_spread(5.2);
    for (s = [-1, 1])
        p_arm_open(sh(s), lerp(sh(s), hand(s), 0.5), hand(s));
}

module person_abstract() {
    adult_abstract();
    for (s = [-1, 1]) a_arm(sh(s), lerp(sh(s), hand(s), 0.5), hand(s));
}

module model() {
    on_base() if (DETAILED) person_detailed(); else person_abstract();
}

figure() model();
