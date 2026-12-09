include <../../../lib/figure.scad>
include <../../../lib/people.scad>
include <../../../lib/people_p1.scad>
// @name: Presenting Person
// @scales: 50 100

// Stylized, faceless adult (5'9") presenting a design, facing -y: the right
// arm points out and up toward the model or drawing at the side, and the
// left arm holds a clipboard against the chest. For architecture reviews.
// Printing: the pointing arm rises 48° above horizontal. The clipboard leans
// back onto the chest, and a 45° wedge under it and under the left forearm
// runs back into the body, so nothing overhangs.

UP   = 48;                                    // pointing arm elevation
AZ   = 32;                                    // turned forward from +x
LEN  = 21.5;
DIR  = [cos(UP) * cos(AZ), -cos(UP) * sin(AZ), sin(UP)];
SH   = shoulder_pt(1);
HAND = SH + DIR * LEN;

// Left arm: upper arm hangs, forearm across the belly under the clipboard.
L_EL   = [-9.2, -1.8, 43.5];
L_HAND = [-1.0, -6.6, 44.6];

// Clipboard: 9 x 12 in, its bottom edge on the forearm, leaning back.
CB_W = 9;  CB_H = 12;  CB_T = 0.9;  CB_TILT = 14;
CB_Y = -7.6;                                  // front-bottom edge
CB_X = -6.2;                                  // left edge

module clipboard() {
    translate([CB_X, CB_Y, 43.2]) rotate([-CB_TILT, 0, 0])
        cbox([CB_W, CB_T, CB_H], bottom = false);
    // Clip at the top.
    translate([CB_X, CB_Y, 43.2]) rotate([-CB_TILT, 0, 0])
        translate([CB_W / 2 - 1.5, -0.6, CB_H - 1.6]) cbox([3, 1.2, 1.4], bottom = false);
}

// Wedge behind and under the clipboard, back to the chest at 45°.
module board_fill() {
    hull() {
        translate([CB_X + 0.5, CB_Y + 0.5, 43.2]) cube([CB_W - 1, 0.1, 0.1]);
        translate([CB_X + 0.5, CB_Y + 0.5, 43.2]) rotate([-CB_TILT, 0, 0])
            translate([0, 0, CB_H - 0.5]) cube([CB_W - 1, 0.1, 0.1]);
        translate([CB_X + 0.5, -1, 43.2 - (CB_Y + 0.5 + 1) * -1]) cube([CB_W - 1, 0.1, 0.1]);
        translate([CB_X + 0.5, -1, 54]) cube([CB_W - 1, 0.1, 0.1]);
    }
}

module left_arm(detailed) {
    if (detailed) p_arm(shoulder_pt(-1), L_EL, L_HAND);
    else a_arm(shoulder_pt(-1), L_EL, L_HAND);
    fill45([0, 4, -4]) seg(lerp(L_EL, L_HAND, 0.3), L_HAND, 2.0, 1.9);
}

module point_arm(detailed) {
    if (detailed) {
        p_arm(SH, lerp(SH, HAND, 0.5), HAND);
        translate(HAND) sphere(r = 1.9);                 // fist
        seg(HAND, HAND + DIR * 3.6, 0.85, 0.8);          // index finger
    } else a_arm(SH, lerp(SH, HAND, 0.5), HAND);
}

module person() {
    if (DETAILED) standing_body(arms = [false, false]); else adult_abstract();
    left_arm(DETAILED);
    point_arm(DETAILED);
    clipboard();
    board_fill();
}

module model() {
    on_base() rotate(50) person();
}

figure() model();
