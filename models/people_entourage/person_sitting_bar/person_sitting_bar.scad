include <../../../lib/figure.scad>
include <../../../lib/people.scad>
include <../../../lib/people_p2.scad>
// @name: Person on Bar Stool
// @scales: 50 100

// Stylized, faceless adult on a 30 in bar stool, leaning forward a little
// with the forearms on the thighs and the heels hooked on the footrest
// ring (11 in, so the soles sit 19 in below the seat). No base: the flat
// seat plane (z = 0) rests on the stool top. Made for the repo's bar stool
// with the seat centre 3 in in front of the hips.
//
// Prints tilted back T degrees and cut flat at the back of the buttocks
// and the heels (see tilt_print() in lib/people_p2.scad). No supports.
// Previews show it upright.

SEAT  = 30;
SOLE  = -19;                         // heels on the footrest ring
LEAN  = 15;
SLOUCH = -15;                 // pelvis tipped forward with the chest (prints within 45°)
NOD   = 4;
TH    = 13;                          // thigh slope down to the knee, deg
KNEE  = [4.6, -16.5 * cos(TH), SEAT_HIP_Z - 16.5 * sin(TH)];
ANK   = [4.6, -5.6, SOLE + 3];       // shins tucked back about 33°
STOOL = [0, -3];                     // stool centre in the seated frame
EDGE  = STOOL[1] - 8;                // stool top's front edge
T     = 58;                          // print tilt, deg
LOW   = DETAILED ? -5.93 : -6.02;         // lowest point once tilted (measured)
DEBUG_NOCLIP = false;

function thigh(t, s = 1) = [s * (3.6 + 1.0 * t / 16.5), -t * cos(TH), SEAT_HIP_Z - t * sin(TH)];

module arms(detailed) {
    for (s = [-1, 1]) {
        sh   = sp_shoulder(s, LEAN, SLOUCH);
        el   = sp_pt([s * 8.6, 0.6, 1.5], LEAN, SLOUCH);
        hand = thigh(12, s) + [s * 0.9, 0, 3.3];
        if (detailed) p_arm(sh, el, hand);
        else seg(sh + [-s * 1.2, 0, -1], el, 2.4, 2.2);
        hull() {
            translate(el) sphere(r = 2.0);
            translate(hand) sphere(r = 1.8);
            translate(thigh(1, s) + [s * 1, 0, 0]) sphere(r = 2.0);
            translate(thigh(12, s) + [s * 0.9, 0, 0]) sphere(r = 1.8);
        }
    }
}

module seated() {
    sp_clip(SOLE, EDGE, 4) {
        sp_torso(LEAN, NOD, SLOUCH, DETAILED);
        sp_legs(KNEE, ANK, 0, DETAILED);
        arms(DETAILED);
    }
}

module model() {
    if (PREVIEW) translate([0, 0, SEAT]) seated();
    else if (DEBUG_NOCLIP) rotate([-T, 0, 0]) seated();
    else tilt_print(T, LOW) seated();
}

figure() model();
