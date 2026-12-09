include <../../../lib/figure.scad>
include <../../../lib/people.scad>
include <../../../lib/people_p1.scad>
// @name: Waving Person
// @scales: 50 100

// Stylized, faceless adult (5'9") waving hello, facing -y: the right upper
// arm rises out to the side at about 52°, the forearm stands nearly upright
// with an open hand, and the left arm hangs relaxed. Every raised part grows
// upward from the shoulder, so it prints without supports.

EL   = [13.2, -0.8, 60.5];
HAND = [15.6, -1.6, 72.0];

module wave_arm() { p_arm_open(shoulder_pt(1), EL, HAND); }

module person_detailed() {
    standing_body(arms = [true, false]);
    wave_arm();
}

module person_abstract() {
    adult_abstract();
    a_arm(shoulder_pt(1), EL, HAND);
}

module model() {
    on_base() rotate(10) if (DETAILED) person_detailed(); else person_abstract();
}

figure() model();
