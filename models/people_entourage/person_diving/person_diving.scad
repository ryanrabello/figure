include <../../../lib/figure.scad>
include <../../../lib/people.scad>
include <../../../lib/people_p3.scad>
// @name: Person Ready to Dive
// @scales: 50 100

// Stylized, faceless adult (5'9") about to dive: up on the toes, knees
// bent, hips back, leaning forward with the arms stretched forward over
// the head (head tucked between them), on a base disc. Stand it at the
// pool edge or on a diving board.
//
// Printing: the torso and arms lean LEAN from vertical (under 45°), so
// their undersides print without supports; the heels are raised and the
// feet stand on the balls of the toes.

LEAN = 40;
HC   = [0, 4.5, 31];                      // hip centre (hips back, knees bent)
function knee(s)  = [s * 3.8, -4.0, 17.5];
function ankle(s) = [s * 3.7, 1.5, 5.5];
function toe(s)   = [s * 3.9, -3.2, 1.0];
DIR = [0, -sin(LEAN + 2), cos(LEAN + 2)];  // arm direction (along the body)

module person(detailed) {
    for (s = [-1, 1]) {
        hip = HC + [s * 3.4, 0, 0];
        if (detailed) p_leg(hip, knee(s), ankle(s), foot = false);
        else { seg(hip, knee(s), 3.4, 3.0); seg(knee(s), ankle(s), 3.0, 2.6); }
        seg(ankle(s), toe(s), 2.1, 1.6);           // foot, heel raised
    }
    if (detailed) p3_trunk(HC, LEAN, LEAN + 6); else p3_trunk_abstract(HC, LEAN, LEAN + 6);
    // Arms straight forward over the head, hands together.
    for (s = [-1, 1]) {
        sh = p3_shoulder(HC, LEAN, s);
        hand = p3_neck(HC, LEAN) + DIR * 21 + [s * 1.6, 0, 0];
        p3_arm(sh, lerp(sh, hand, 0.5) + [s * 0.5, 0, 0], hand, detailed);
        translate(hand) sphere(r = 1.9);
    }
}

module model() {
    // Turned so the lean reads in the preview view.
    p3_on_base(24) rotate(-50) translate([0, 2, 0]) person(DETAILED);
}

figure() model();
