// people_p1.scad: extra helpers for the expressive standing poses.
//
// Include AFTER figure.scad and people.scad:
//
//   include <../../../lib/figure.scad>
//   include <../../../lib/people.scad>
//   include <../../../lib/people_p1.scad>
//
// Real-world inches, same frame as people.scad (faces -y, base top z = 0).

// Fill under a part at 45°: hull of the children and a copy moved by v.
// With v = [0, d, -d] (back and down by the same amount) a forearm held
// across the chest gets a 45° underside that runs into the body.
module fill45(v) {
    hull() { children(); translate(v) children(); }
}

// Detailed arm with an open, flat hand (a mitten-shaped paddle) at the end,
// pointing along the forearm. The palm faces along `palm` (default -y,
// toward the viewer). Used for waves, cheers and presenting gestures.
module p_arm_open(sh, el, hand, k = 1, palm = [0, 1, 0]) {
    p_arm(sh, el, hand, k);
    p_open_hand(el, hand, k, palm);
}
module p_open_hand(el, hand, k = 1, palm = [0, 1, 0]) {
    d = (hand - el) / norm(hand - el);
    c = cross(d, palm);
    w = c / norm(c);
    hull() for (t = [0.4, 2.8], u = [-1, 1])
        translate(hand + d * t * k + w * u * 0.9 * k) sphere(r = max(1.1 * k, mf(0) / 2));
}

// Abstract (1:100) arm: one or two plain segments, a bit thicker so they
// stay above the minimum feature size.
module a_arm(sh, el, hand) {
    seg(sh, el, 2.3, 2.1);
    seg(el, hand, 2.1, 1.9);
}

// Abstract body without arms: capsule torso on the legs, neck and head,
// matching adult_abstract().
module a_body(h = ADULT_H) { adult_abstract(h); }

// Standing body without arms, feet planted at ankles ±ax apart (the
// reference adult stands at 3.6): legs, pelvis, chest, neck and head.
module body_spread(ax = 4.6) {
    for (s = [-1, 1]) p_leg_straight(hip_pt(s), [s * ax, 0, 3]);
    p_pelvis([0, 0, 34]);
    p_chest([0, 0, WAIST_Z]);
    translate([0, 0, NECK_Z]) cylinder(h = 8, r = max(2.3, mf(0) / 2));
    translate([0, 0, head_z()]) sphere(r = HEAD_R);
}
