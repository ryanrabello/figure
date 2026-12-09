include <../../../lib/figure.scad>
include <../../../lib/people.scad>
include <../../../lib/people_p2.scad>
// @name: Person Sitting on Pool Edge
// @scales: 50 100

// Stylized, faceless adult sitting on a ledge (the edge of a pool) with the
// hands on the ledge beside the hips and the legs hanging straight down,
// feet relaxed, about 18 in into the water. No base: the flat seat plane
// (z = 0, buttocks, thighs and palms) rests on the ledge, with the backs of
// the knees at its edge (y = -13 in the model's frame); the shins hang
// just in front of the wall below.
//
// Prints tilted back T degrees and cut flat at the back of the buttocks
// and the heels (see tilt_print() in lib/people_p2.scad). Hanging legs
// leave only a small window for the tilt (45° for the seat plane, the shin
// slant for the calves), so the shins slant back a few degrees. No
// supports. Previews show it upright, the seat plane at 18 in.

SEAT  = 18;                          // preview: seat plane height
SOLE  = -20;                         // lowest toe, below the seat plane
LEAN  = 4;
SLOUCH = -4;                 // pelvis tipped forward with the chest (prints within 45°)
NOD   = 10;
KNEE  = [4.0, -16.5, SEAT_HIP_Z];
ANK   = [4.2, -15.4, SEAT_HIP_Z - 17.9];  // shins slant back 3.5°
PF    = 20;                          // feet relaxed, toes down
EDGE  = -13;                         // ledge edge
T     = 47;                          // print tilt, deg
LOW   = DETAILED ? -3.06 : -3.07;    // lowest point once tilted (measured)
DEBUG_NOCLIP = false;

HAND = [10.6, 2.6, 1.7];             // right palm on the ledge

module arms(detailed) {
    for (s = [-1, 1]) {
        sh = sp_shoulder(s, LEAN, SLOUCH);
        hand = p2m(HAND, s);
        el = lerp(sh, hand, 0.5) + [s * 0.8, 0.4, 0];
        if (detailed) p_arm(sh, el, hand);
        else { seg(sh, el, 2.4, 2.2); seg(el, hand, 2.2, 2.0); }
        // Flat hand on the ledge.
        hull() for (t = [0, 2.2]) translate(hand + [s * 0.3, -t, 0]) sphere(r = 1.8);
    }
}

module seated() {
    sp_clip(SOLE, EDGE) {
        sp_torso(LEAN, NOD, SLOUCH, DETAILED);
        sp_legs(KNEE, ANK, PF, DETAILED);
        arms(DETAILED);
    }
}

module model() {
    if (PREVIEW) translate([0, 0, SEAT]) seated();
    else if (DEBUG_NOCLIP) rotate([-T, 0, 0]) seated();
    else tilt_print(T, LOW) seated();
}

figure() model();
