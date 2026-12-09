include <../../../lib/figure.scad>
include <../../../lib/people.scad>
include <../../../lib/people_p2.scad>
// @name: Thinking Person (Seated)
// @scales: 50 100

// Stylized, faceless adult seated deep in thought: leaning well forward,
// right elbow on the right knee and chin on the fist, left forearm on the
// left thigh. No base: the flat seat plane (z = 0) rests on a chair seat
// and the soles reach the floor. Made for the repo's dining chair (seat
// pad top 19 in at 1:50, 18 in at 1:100).
//
// Prints tilted back T degrees and cut flat at the back of the buttocks
// and the heels (see tilt_print() in lib/people_p2.scad). The right arm is
// filled down to the thigh as one solid fold, so the arm that drops
// forward to the knee never prints as an overhang. No supports. Previews
// show it upright.

SEAT  = DETAILED ? 19 : 18;
SOLE  = -SEAT;
LEAN  = 50;
SLOUCH = -7;                 // pelvis tipped forward with the chest (prints within 45°)
NOD   = 10;
KNEE  = [4.1, -16.5, SEAT_HIP_Z];
ANK   = [4.3, -12.4, SOLE + 3];
T     = 50;                          // print tilt, deg
LOW   = DETAILED ? -3.19 : -3.17;    // lowest point once tilted (measured)
DEBUG_NOCLIP = false;

HEAD = sp_head(LEAN, NOD, SLOUCH);
FIST = HEAD + [0.8, 0.4, -6.2];     // under the chin
R_EL = [4.4, -12.5, 8.0];           // right elbow on the thigh by the knee
L_EL = [-5.6, -5.5, 8.6];           // left elbow on the thigh
L_HAND = [-4.8, -15.5, 7.6];        // left hand on the knee

module arms(detailed) {
    shr = sp_shoulder(1, LEAN, SLOUCH);
    shl = sp_shoulder(-1, LEAN, SLOUCH);
    // Right arm: shoulder, elbow on the knee, fist under the chin, with the
    // fold under the upper arm filled down to the thigh.
    if (detailed) p_arm(shr, R_EL, FIST);
    else { seg(shr, R_EL, 2.4, 2.2); seg(R_EL, FIST, 2.2, 2.1); }
    translate(FIST) sphere(r = 2.1);
    hull() {
        translate(shr) sphere(r = 2.0);
        translate(R_EL) sphere(r = 1.9);
        translate([4.0, -4, SEAT_HIP_Z + 1]) sphere(r = 2.0);
        translate([4.0, -12.5, SEAT_HIP_Z + 1]) sphere(r = 1.9);
    }
    // Left arm: forearm along the thigh to the knee, filled to the thigh.
    if (detailed) p_arm(shl, L_EL, L_HAND);
    else seg(shl, L_EL, 2.4, 2.2);
    hull() {
        translate(L_EL) sphere(r = 2.0);
        translate(L_HAND) sphere(r = 1.8);
        translate([-4.6, L_EL[1], SEAT_HIP_Z]) sphere(r = 2.0);
        translate([-4.6, L_HAND[1], SEAT_HIP_Z]) sphere(r = 1.8);
    }
}

module seated() {
    sp_clip(SOLE) {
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
