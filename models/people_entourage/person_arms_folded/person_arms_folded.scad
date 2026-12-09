include <../../../lib/figure.scad>
include <../../../lib/people.scad>
include <../../../lib/people_p1.scad>
// @name: Person with Arms Folded
// @scales: 50 100

// Stylized, faceless adult (5'9") standing with arms crossed over the chest,
// facing -y. The upper arms hang close to the sides, the forearms cross in
// front of the chest (right over left), and each forearm has a 45° fill
// underneath that runs back into the chest, so nothing prints in mid-air.

function el(s) = [s * 9.0, -1.8, 44.5];
// Each hand tucks in front of the opposite upper arm.
function hand(s) = [-s * 6.6, s > 0 ? -5.6 : -4.4, s > 0 ? 48.8 : 47.0];

module forearm(s) { seg(el(s), hand(s), 2.1, 1.9); }

module arms() {
    for (s = [-1, 1]) {
        seg(shoulder_pt(s), el(s), 2.2, 2.1);
        forearm(s);
        // The fill stops short of the elbow, which the upper arm holds up.
        fill45([0, 4, -4]) seg(lerp(el(s), hand(s), 0.3), hand(s), 2.0, 1.9);
    }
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
    on_base() rotate(-15) if (DETAILED) person_detailed(); else person_abstract();
}

figure() model();
