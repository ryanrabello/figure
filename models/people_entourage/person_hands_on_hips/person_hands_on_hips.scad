include <../../../lib/figure.scad>
include <../../../lib/people.scad>
include <../../../lib/people_p1.scad>
// @name: Person with Hands on Hips
// @scales: 50 100

// Stylized, faceless adult (5'9") standing upset with fists on the hips and
// elbows out to the sides, facing -y, feet planted a little apart. Each
// elbow is the outermost point of its arm; a 45° tuck under it runs back
// down into the waist, so the elbow never prints as a ledge in mid-air.

function el(s)   = [s * 14.2, 1.0, 45.0];
function fist(s) = [s * 7.8, -0.4, 37.0];

module arms() {
    for (s = [-1, 1]) {
        p_arm(shoulder_pt(s), el(s), fist(s));
        translate(fist(s)) sphere(r = 2.1);
        // 45° tuck under the elbow, down and in along the forearm.
        p_tuck(el(s), [s * 9.6, 0.4, 40.0]);
    }
}

module person_detailed() {
    body_spread(4.8);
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
