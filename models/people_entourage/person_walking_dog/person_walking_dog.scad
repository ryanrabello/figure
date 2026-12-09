include <../../../lib/figure.scad>
include <../../../lib/people.scad>
include <../../../lib/people_p3.scad>
include <../../../lib/dog.scad>
// @name: Person Walking a Dog
// @scales: 50 100

// Stylized, faceless adult (5'9") mid-stride, walking a medium dog on a
// leash at their left side, both facing -y, on one shared slot base. The
// leash is a straight rod from the hand down to the dog's collar, dipping
// at over 45° (so it also holds up the hand); never thinner than 0.8 mm.

HIP_Z  = 33;
STRIDE = 9;
function ank(s) = [s * 3.6, -s * STRIDE, 3];

DOG_POS = [21, 1, 0];                         // dog centre (paws at z = 0)
HAND    = [11.0, -7, 34];                       // right hand, holding the leash
COLLAR  = DOG_POS + DOG_COLLAR;
LEASH_R = max(0.9, mf(0) / 2);

module person(detailed) {
    hc = [0, 0, HIP_Z];
    for (s = [-1, 1]) {
        hip = [s * 3.4, 0, HIP_Z];
        knee = lerp(hip, ank(s), 0.5) + [0, s > 0 ? 0 : -1.0, 0];
        p3_leg(hip, knee, ank(s), detailed);
    }
    if (detailed) p3_trunk(hc); else p3_trunk_abstract(hc);
    // Arms are modelled mirrored (the whole figure is mirrored in model()).
    // Left arm swings forward a little, hand tucked at the hip.
    shl = p3_shoulder(hc, 0, -1);
    lh = [-8.4, -2.6, HIP_Z - 1.6];
    p3_arm(shl, lerp(shl, lh, 0.5) + [0, -0.3, 0], lh, detailed);
    p_tuck(lh, [-5.8, -1.0, HIP_Z - 6]);
    // Right arm reaches forward and out, holding the leash.
    shr = p3_shoulder(hc, 0, 1);
    p3_arm(shr, lerp(shr, HAND, 0.5) + [0.8, 0.6, 0], HAND, detailed);
    translate(HAND) sphere(r = 1.9);
}

module leash() { seg(HAND, COLLAR, LEASH_R, LEASH_R); }

module slot_base() {
    hull() {
        ccyl(h = BASE_T, d = 25, bottom = false);
        for (y = [-8, 8]) translate([DOG_POS[0], DOG_POS[1] + y, 0])
            ccyl(h = BASE_T, d = 13, bottom = false);
    }
}

module model() {
    // Turned so the stride, the leash and the dog all read in the preview.
    rotate(-45) mirror([1, 0, 0]) translate([-9, 0, 0]) {
        slot_base();
        p3_clip() translate([0, 0, BASE_T]) {
            person(DETAILED);
            translate(DOG_POS) dog_standing();
            leash();
        }
    }
}

figure() model();
