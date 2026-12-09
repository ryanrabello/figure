include <../../../lib/figure.scad>
include <../../../lib/people.scad>
// @name: Sitting Person
// @scales: 50 100

// Stylized, faceless seated adult to PLACE ON a sofa, chair or bench (no
// base disc). Modelled in the seated pose: the flat underside of the
// buttocks and thighs is the seat plane (z = 0), the lower legs hang in
// front and the flat soles sit 17.75 in below it, so the feet rest on the
// floor of an 18 in seat. Butt-to-knee is about 24 in, so it fits sofas and
// dining chairs. Hands rest on the thighs.
//
// Printing: upright, the thighs would overhang the floor. Instead the STL
// is exported tilted back TILT degrees: the seat plane and soles then lean
// at TILT (over 45°), the back, arms and shins lean the other way at under
// 45° (the torso tips forward and the shins slant back to allow for it),
// and the figure stands on two small flats cut by the bed plane: one at the
// back of the buttocks (where a seat meets its back cushion) and one at the
// heels. No supports needed. Previews show it upright, seated in mid-air.

TILT   = 48;          // print tilt, deg (front rises)
CUT    = 2.0;         // print contact plane, in above the lowest point
DEBUG_NOCLIP = false; // export without the print cut (for measuring)

// Arms: upper arm down and slightly back, forearm resting on the thigh.
module arms(detailed) {
    for (s = [-1, 1]) {
        sh   = seat_shoulder(s);
        el   = [s * 8.6, sh[1] + 1.6, 13];
        hand = [s * 4.9, -7.5, 7.8];
        if (detailed) p_arm(sh, el, hand);
        // Fill under the forearm down to the thigh, so it never prints as
        // a sloped bridge. (At 1:100 this is the whole, merged arm.)
        hull() {
            translate(el) sphere(r = 2.0);
            translate(hand) sphere(r = 1.8);
            translate([s * 4.6, el[1] + 1, SEAT_HIP_Z]) sphere(r = 2.0);
            translate([s * 4.6, -7.5, SEAT_HIP_Z]) sphere(r = 1.8);
        }
    }
}

module seated() {
    seated_clip() {
        if (DETAILED) seated_body(); else seated_body_abstract();
        arms(DETAILED);
    }
}

// Height of the lowest point once tilted, found by measuring the STL (see
// DEBUG_NOCLIP): the buttocks and heels bottom out at about this z'.
LOW = -3.2;

module model() {
    if (PREVIEW) translate([0, 0, -SEAT_SOLE]) seated();
    else if (DEBUG_NOCLIP) rotate([-TILT, 0, 0]) seated();
    else translate([0, 0, -(LOW + CUT)])
        intersection() {
            rotate([-TILT, 0, 0]) seated();
            translate([-100, -100, LOW + CUT]) cube([200, 200, 200]);
        }
}

figure() model();
