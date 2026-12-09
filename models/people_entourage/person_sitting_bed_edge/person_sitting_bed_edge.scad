include <../../../lib/figure.scad>
include <../../../lib/people.scad>
include <../../../lib/people_p2.scad>
// @name: Person Sitting on Bed Edge
// @scales: 50 100

// Stylized, faceless adult perched on the edge of a bed, leaning forward
// with the hands on the thighs and the feet on the floor. No base: the
// flat seat plane (z = 0, under the buttocks only) rests on the mattress
// and the thighs slope down over its edge. Made for the repo's queen bed:
// duvet top 23.5 in at 1:50 (the 1:100 bed has a plain 22 in mattress).
//
// Prints tilted back T degrees and cut flat at the back of the buttocks
// and the heels (see tilt_print() in lib/people_p2.scad). The sloped
// thighs need a steeper tilt than Sitting Person, so the chest, upper arms
// and shins lean forward to match. No supports. Previews show it upright.

SEAT  = DETAILED ? 23.5 : 22;
SOLE  = -SEAT;
LEAN  = 24;
SLOUCH = -24;                 // pelvis tipped forward with the chest (prints within 45°)
NOD   = 4;
TH    = 21;                          // thigh slope down to the knee, deg
KNEE  = [4.2, -16.5 * cos(TH), SEAT_HIP_Z - 16.5 * sin(TH)];
ANK   = [4.4, -7.9, SOLE + 3];       // shins slant back about 23°
EDGE  = -1;                          // bed edge (y): seat contact behind it
T     = 67;                          // print tilt, deg
LOW   = DETAILED ? -3.93 : -3.93;         // lowest point once tilted (measured)
DEBUG_NOCLIP = false;

// A point on the right thigh's axis, t inches forward of the hip.
function thigh(t, s = 1) = [s * (3.6 + 0.6 * t / 16.5), -t * cos(TH), SEAT_HIP_Z - t * sin(TH)];

// Upper arms follow the chest's lean, forearms rest on the thighs, filled
// down to the thigh so they never print as sloped bridges.
module arms(detailed) {
    for (s = [-1, 1]) {
        sh   = sp_shoulder(s, LEAN, SLOUCH);
        el   = sp_pt([s * 8.6, 0.6, 1.5], LEAN, SLOUCH);
        hand = thigh(11.5, s) + [s * 0.9, 0, 3.3];
        if (detailed) p_arm(sh, el, hand);
        else seg(sh + [-s * 1.2, 0, -1], el, 2.4, 2.2);
        hull() {
            translate(el) sphere(r = 2.0);
            translate(hand) sphere(r = 1.8);
            translate(thigh(1, s) + [s * 1, 0, 0]) sphere(r = 2.0);
            translate(thigh(11.5, s) + [s * 0.9, 0, 0]) sphere(r = 1.8);
        }
    }
}

module seated() {
    sp_clip(SOLE, EDGE) {
        sp_torso(LEAN, NOD, SLOUCH, DETAILED);
        sp_legs(KNEE, ANK, 0, DETAILED);
        arms(DETAILED);
    }
}

module model() {
    if (PREVIEW) translate([0, 0, -SOLE]) seated();
    else if (DEBUG_NOCLIP) rotate([-T, 0, 0]) seated();
    else tilt_print(T, LOW) seated();
}

figure() model();
