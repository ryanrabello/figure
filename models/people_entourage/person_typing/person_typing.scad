include <../../../lib/figure.scad>
include <../../../lib/people.scad>
include <../../../lib/people_p2.scad>
// @name: Person Typing (Seated)
// @scales: 50 100

// Stylized, faceless adult sitting upright with the forearms reaching
// forward to a keyboard on a 29 in desk. No base: the flat seat plane
// (z = 0) rests on a chair seat and the soles reach the floor. Made for the
// repo's dining chair (seat pad top 19 in at 1:50, 18 in at 1:100); the
// hands sit just above a 29 in desk top, about 14 in in front of the hips.
//
// Prints tilted back T degrees and cut flat at the back of the buttocks
// and the heels (see tilt_print() in lib/people_p2.scad). Tilted, the
// forearms point up and out at T and need no web or fill; the elbows sit a
// little behind the shoulders so the upper arms stay within 45° too. No
// supports. Previews show it upright.

SEAT  = DETAILED ? 19 : 18;
SOLE  = -SEAT;
DESK  = 29;
LEAN  = 6;
SLOUCH = -5;                 // pelvis tipped forward with the chest (prints within 45°)
NOD   = 8;
KNEE  = [4.1, -16.5, SEAT_HIP_Z];
ANK   = [4.3, -12.4, SOLE + 3];
T     = 48;                          // print tilt, deg
LOW   = DETAILED ? -3.82 : -3.15;    // lowest point once tilted (measured)
DEBUG_NOCLIP = false;

EL   = [9.6, 2.6, 10.2];                 // right elbow: clears 8 in office-chair armrests
HAND = [4.6, -13.5, DESK - SEAT + 2.0];   // right hand, over the keys

module arms(detailed) {
    for (s = [-1, 1]) {
        sh = sp_shoulder(s, LEAN, SLOUCH);
        el = p2m(EL, s);
        hand = p2m(HAND, s);
        if (detailed) p_arm(sh, el, hand);
        else { seg(sh, el, 2.4, 2.2); seg(el, hand, 2.2, 2.0); }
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
