include <../../../lib/figure.scad>
include <../../../lib/people.scad>
// @name: Person Carrying a Box
// @scales: 50 100

// Stylized, faceless adult (5'9") holding a moving box in front at waist
// height, facing -y; good for warehouse and loading scenes. The hands hold
// the box's bottom edges with the forearms sloping down at about 48°. A
// 45° wedge under the box runs back into the thighs (read as the lap and
// shadow under the box) so the box prints without supports.

BOX   = [16, 11, 12];        // width, depth, height, in
BOX_Z = 34;                  // box bottom
BOX_Y = -4.5;                // box back face (against the belly)

module box() {
    translate([-BOX[0] / 2, BOX_Y - BOX[1], BOX_Z]) cbox(BOX, bottom = false);
    // 45° wedge from the box's front-bottom edge back down into the thighs,
    // narrowing to the legs at 45° on the sides too.
    drop = -3 - (BOX_Y - BOX[1]) + 0.6;      // front edge back to y = -3
    hull() {
        translate([-BOX[0] / 2, BOX_Y - BOX[1], BOX_Z]) cube([BOX[0], BOX[1], 0.1]);
        translate([-5, -3, BOX_Z - drop]) cube([10, 2, 0.1]);
    }
}

module person_detailed() {
    standing_body(arms = [false, false]);
    for (s = [-1, 1]) {
        sh = shoulder_pt(s);
        el = [s * 8.8, 0.6, 44];
        hand = [s * (BOX[0] / 2 + 0.6), BOX_Y - 2.7, BOX_Z + 0.6];
        p_arm(sh, el, hand);
    }
}

module person_abstract() {
    adult_abstract();
}

module model() {
    // Turned on the disc so the box reads in the standard preview view.
    on_base() rotate(-30) translate([0, 2.5, 0]) {
        if (DETAILED) person_detailed(); else person_abstract();
        box();
    }
}

figure() model();
