include <../../../lib/figure.scad>
include <../../../lib/people.scad>
include <../../../lib/people_p2.scad>
// @name: Person Lounging on Sofa
// @scales: 50 100

// Stylized, faceless adult lounging deep in a sofa: slouched, back
// reclined against the back cushions, hands in the lap and feet on the
// floor. No base: the flat seat plane (z = 0) rests on an 18 in seat
// cushion, and the buttocks sit far enough forward on it that the shins
// clear the sofa's front (made for the repo's 3-seat sofa).
//
// Prints lying on its back: tilted back T degrees, the slumped back
// (pelvis rolled back as far as the chest) is cut flat on the bed, the
// seat plane leans at T and the shins slant back just enough to stay
// within 45°. No supports. Previews show it upright. On the 3-seat sofa
// the hip joints sit about 9 in behind the cushions' front edge.

SEAT   = 18;
SOLE   = -SEAT;
LEAN   = -45;                  // chest recline, deg
SLOUCH = 45;                   // pelvis rolled back, deg (slumped)
NOD    = 33;                   // head tipped forward over the chest
KNEE   = [4.4, -16.5, 3];
ANK    = [4.6, -15.4, SOLE + 3];   // shins slant back 4°
T      = 47.3;                 // print tilt: the tapered chest back lies flat
LOW    = DETAILED ? -3.62 : -3.62; // lowest point once tilted (measured)
DEBUG_NOCLIP = false;

// Arms lie along the reclined back, forearms come forward into the lap.
module arms(detailed) {
    for (s = [-1, 1]) {
        sh   = sp_shoulder(s, LEAN, SLOUCH);
        el   = sp_pt([s * 8.9, 1.8, 1.5], LEAN, SLOUCH);
        hand = [s * 4.3, -8.5, 7.4];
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
