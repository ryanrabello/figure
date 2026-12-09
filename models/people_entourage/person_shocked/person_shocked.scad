include <../../../lib/figure.scad>
include <../../../lib/people.scad>
include <../../../lib/people_p1.scad>
// @name: Shocked Person
// @scales: 50 100

// Stylized, faceless adult (5'9") clutching their head in shock, facing -y:
// both hands on the sides of the head, elbows flung out. Upper arms rise at
// about 50° and forearms at about 47°, so every arm part grows upward from
// the shoulders without supports.

HZ = head_z();
function el(s)   = [s * 13.4, -1.4, 60.0];
function hand(s) = [s * 4.3, -1.2, HZ + 4.6];

module arms() {
    for (s = [-1, 1]) p_arm(shoulder_pt(s), el(s), hand(s));
}

module person_detailed() {
    standing_body(arms = [false, false]);
    arms();
}

module person_abstract() {
    adult_abstract();
    arms();
}

module model() {
    on_base() if (DETAILED) person_detailed(); else person_abstract();
}

figure() model();
