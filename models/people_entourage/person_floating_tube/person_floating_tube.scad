include <../../../lib/figure.scad>
include <../../../lib/people.scad>
include <../../../lib/people_p3.scad>
// @name: Person Floating in a Tube
// @scales: 50 100

// Stylized, faceless adult lounging in a ring float (a 47 in torus): seat
// in the hole, back and head resting on the back of the ring, knees over
// the front with the lower legs in the water, arms draped along the sides.
// Cut flat at the waterline (z = 0), so it sits on a pool's water surface;
// no base disc.
//
// Printing: the waterline cut through the ring is the flat bottom. The
// tube's centre floats only TUBE_Z above the water, so its outer wall
// leans out well under 45°. The torso leans back under 45° onto the ring,
// the head and arms rest on the tube, the shins come down at about 50°
// into the water, and the thighs are filled down to the water (hidden
// inside the ring) so they never overhang.

RING_R = 18;          // tube centre-line radius
TUBE_R = 5.5;         // tube radius
TUBE_Z = 1.5;         // tube centre above the waterline

HC    = [0, 4, -6];                       // hip centre, in the water
NECK  = [0, 13.5, 7.5];
HEAD  = [0, 17.5, 12.4];
function knee(s) = [s * 4.2, -17, 9.8];
function foot(s) = [s * 4.6, -26.5, -2];

module tube() {
    translate([0, 0, TUBE_Z]) rotate_extrude($fn = DETAILED ? 64 : 32)
        translate([RING_R, 0]) circle(r = TUBE_R);
}

module person(detailed) {
    // Torso from the hips (under water) leaning back to the shoulders.
    lean = -atan2(NECK[1] - HC[1], NECK[2] - HC[2]);     // negative: back
    translate(HC) rotate([lean, 0, 0]) {
        if (detailed) { p_pelvis([0, 0, 0]); p_chest([0, 0, 6.5]); }
        else hull() { sphere(r = 6); translate([0, 0, 13]) sphere(r = 8.2); }
    }
    p_head(NECK, HEAD);
    sh = [for (s = [-1, 1]) rot_x(HC + [s * 8.4, 0, 19], lean, HC)];
    for (s = [-1, 1]) {
        hip = [s * 3.4, HC[1] - 1, HC[2]];
        // Thigh up over the front of the ring, filled down to the water.
        hull() {
            translate(hip) sphere(r = 3.2);
            translate(knee(s)) sphere(r = 2.8);
            translate(hip - [0, 0, 6]) sphere(r = 3.2);
            translate(knee(s) - [0, -4, 14]) sphere(r = 2.8);
        }
        seg(knee(s), foot(s), detailed ? 2.6 : 3.0, detailed ? 2.2 : 2.6);
        // Arms draped along the top of the ring.
        el = [s * 15.4, 8.8, 8.2];
        hand = [s * 17.6, -1.5, 7.9];
        p3_arm(sh[(s + 1) / 2], el, hand, detailed);
        translate(hand) sphere(r = 2.0);
    }
}

module model() {
    rotate(-30) p3_clip() {
        tube();
        person(DETAILED);
    }
}

figure() model();
