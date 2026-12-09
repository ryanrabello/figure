include <../../../lib/figure.scad>
include <../../../lib/people.scad>
include <../../../lib/people_p3.scad>
// @name: Swimmer
// @scales: 50 100

// Stylized, faceless swimmer doing front crawl, cut flat at the waterline
// (z = 0) so it sits on a pool's water surface; no base disc. Only what is
// above the water is modelled: the back of the head, the shoulders and
// upper back (rolled a little toward the breathing side), and the right
// arm in its recovery, elbow high, reaching forward into the water.
//
// Printing: flat waterline on the bed. The recovering arm is an arch: the
// upper arm rises steeply from the shoulder and the forearm comes down at
// over 45° to where the hand enters the water, so it prints without
// supports.

ROLL = 14;                                 // body roll toward the right arm

EL   = [11.4, -5.0, 9.5];                  // right elbow, high
HAND = [8.4, -14.5, -1.5];                 // right hand, entering the water
HEAD = [0, -8.0, -0.9];                    // head centre (mostly in the water)

module body(detailed) {
    rotate([0, -ROLL, 0]) {
        // Shoulder blades and upper back, sloping down into the water.
        hull() {
            for (s = [-1, 1]) translate([s * 6.0, 1.5, -2.3]) sphere(r = 3.4);
            translate([0, 12, -7.2]) sphere(r = 4.2);
        }
        // Rounded shoulder caps.
        for (s = [-1, 1]) translate([s * 7.8, 0.2, -2.0]) sphere(r = 2.8);
        // Neck and the back of the head.
        seg([0, 0, -2.0], HEAD + [0, 2, 0], 2.6, 2.6);
        translate(HEAD) sphere(r = HEAD_R);
    }
    // Recovering right arm (not rolled, so its angles stay as set).
    p3_arm([7.6, 0.2, 0.2], EL, HAND, detailed);
}

module model() {
    // Turned so the reaching arm reads in the preview view.
    rotate(-30) p3_clip() body(DETAILED);
}

figure() model();
