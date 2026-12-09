include <../../../lib/figure.scad>
include <../../../lib/people.scad>
include <../../../lib/people_p3.scad>
include <../../../lib/dog.scad>
// @name: Person Patting a Dog
// @scales: 50 100

// "Good doggie": a stylized, faceless adult (5'9") bends at the waist over
// a sitting dog and reaches down to pat its head with both hands, on one
// shared slot base.
// The torso leans LEAN (under 45°, so its front prints without supports);
// the patting hand rests on the dog's head, which holds it up, and the
// other rubs the side of its head.

LEAN = 40;                     // torso lean from vertical, deg
TILT = 34;                     // neck angle from vertical, deg
HC   = [0, 2, 33.5];           // hip centre (hips pushed back a little)

DOG_POS  = [3, -25, 0];        // sitting dog, turned to face the person (+y)
PET_HEAD = DOG_POS + [-SIT_HEAD[0], -SIT_HEAD[1], SIT_HEAD[2]];
PAT      = PET_HEAD + [0, 0.5, DOG_HEAD_R + 0.6];   // hand on top of the head

module person(detailed) {
    for (s = [-1, 1]) {
        hip = [s * 3.4, HC[1], HC[2]];
        ank = [s * 3.6, 0, 3];
        p3_leg(hip, lerp(hip, ank, 0.5), ank, detailed);
    }
    if (detailed) p3_trunk(HC, LEAN, TILT); else p3_trunk_abstract(HC, LEAN, TILT);
    // Right arm reaches down and forward to the dog's head.
    shr = p3_shoulder(HC, LEAN, 1);
    p3_arm(shr, [9.5, -17.5, 41], PAT, detailed);
    translate(PAT) sphere(r = 1.9);
    // Left hand rubs the side of the dog's head, tucked down into its neck.
    shl = p3_shoulder(HC, LEAN, -1);
    lh = PET_HEAD + [-DOG_HEAD_R - 0.6, 0.6, -0.5];
    p3_arm(shl, lerp(shl, lh, 0.5) + [-1.5, 0, 0], lh, detailed);
    translate(lh) sphere(r = 1.9);
    p_tuck(lh, PET_HEAD + [-1.0, 0.8, -4.5]);
}

module slot_base() {
    hull() {
        translate([0, -1, 0]) ccyl(h = BASE_T, d = 21, bottom = false);
        translate([DOG_POS[0], DOG_POS[1] - 4, 0]) ccyl(h = BASE_T, d = 15, bottom = false);
    }
}

module model() {
    // Turned so the bend and the dog read in the standard preview view.
    rotate(-60) translate([0, 11, 0]) {
        slot_base();
        p3_clip() translate([0, 0, BASE_T]) {
            person(DETAILED);
            translate(DOG_POS) rotate(180) dog_sitting();
        }
    }
}

figure() model();
