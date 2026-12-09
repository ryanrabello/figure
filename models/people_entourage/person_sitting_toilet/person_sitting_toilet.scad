include <../../../lib/figure.scad>
include <../../../lib/people.scad>
include <../../../lib/people_p2.scad>
// @name: Person on Toilet
// @scales: 50 100

// Stylized, faceless adult sitting on a closed toilet, leaning forward a
// little with the forearms on the thighs. No base: like Sitting Person,
// the flat seat plane (z = 0) rests on the seat and the soles reach the
// floor. Sized for the repo's toilet: lid top at 16.6 in (1:50; the 1:100
// toilet has no lid, rim at 15 in).
//
// Prints tilted back T degrees and cut flat at the back of the buttocks
// and the heels (see tilt_print() in lib/people_p2.scad); no supports.
// Previews show it upright, seated in mid-air.

SEAT = DETAILED ? 16.6 : 15;     // seat height it is made for
SOLE = -SEAT;
LEAN = 15;                       // chest lean forward, deg
SLOUCH = -7;                 // pelvis tipped forward with the chest (prints within 45°)
NOD  = 6;
KNEE = [4.3, -15.5, 2.8];        // right knee (seated frame)
ANK  = [4.4, -8.5, SOLE + 3];    // right ankle: shins slant back under the bowl rim
T    = 50;                       // print tilt, deg
LOW  = DETAILED ? -4.49 : -3.46; // lowest point once tilted (measured)
DEBUG_NOCLIP = false;

// Upper arms hang a little back, forearms rest on the thighs; the forearm
// is filled down to the thigh so it never prints as a sloped bridge.
module arms(detailed) {
    for (s = [-1, 1]) {
        sh   = sp_shoulder(s, LEAN, SLOUCH);
        el   = [s * 8.4, sh[1] + 1.8, 12.5];
        hand = [s * 5.0, -11.5, 7.6];
        if (detailed) p_arm(sh, el, hand);
        else seg(sh + [-s * 1.2, 0, -1], el, 2.4, 2.2);
        hull() {
            translate(el) sphere(r = 2.0);
            translate(hand) sphere(r = 1.8);
            translate([s * 4.6, el[1] + 1, SEAT_HIP_Z]) sphere(r = 2.0);
            translate([s * 4.6, hand[1], SEAT_HIP_Z]) sphere(r = 1.8);
        }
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
