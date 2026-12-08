include <../../../lib/figure.scad>
// @name: Storage Box
// @scales: 50

// Lidded storage box, 12 W x 10 D x 9 H, for one bookcase opening (fits
// SHELF_ITEM_MAX_H x SHELF_ITEM_MAX_D). The lid is a little larger than the
// body and its 45° bottom chamfer meets the body's top chamfer, forming a
// V seam all round. The body's corner chamfers are smaller than the lid's
// so the lid's underside is fully carried. Each end has a hand-hole, and the front a label
// recess; their ceilings slope 45° into the box, so nothing bridges.
// Real-world inches.

W = 12;  D = 10;  H = 9;
LID_H  = 2.0;                 // lid height
LID_O  = 0.3;                 // lid overhang past the body, each side
HOLE_W = 4.0;  HOLE_H = mf(1.6);  HOLE_D = 0.8;  HOLE_Z = 4.6;
LABEL_W = 3.6; LABEL_H = 1.8;     LABEL_D = 0.4;  LABEL_Z = 3.4;

// A recess cut into a face at y = 0, going toward +y: the opening is
// `shape` (2D, in x-z) just outside the face; at depth d the same shape is
// a little more than d lower, so the ceiling slopes down steeper than 45°.
module recess(d) {
    e = 0.2;                  // start just outside the face
    hull() {
        translate([0, -e, 0]) rotate([90, 0, 0]) linear_extrude(0.01) children();
        translate([0, d, -(d + e) * 1.05]) rotate([90, 0, 0])
            linear_extrude(0.01) children();
    }
}

module stadium(w, h)
    hull() for (x = [h / 2, w - h / 2]) translate([x, h / 2]) circle(d = h, $fn = 32);

module model() {
    BW = W - 2 * LID_O;  BD = D - 2 * LID_O;
    difference() {
        union() {
            translate([LID_O, LID_O, 0]) cbox([BW, BD, H - LID_H + 0.5], c = 0.4, bottom = false);
            translate([0, 0, H - LID_H]) cbox([W, D, LID_H]);
        }
        // Hand-holes in both ends (x = LID_O and x = W - LID_O faces).
        for (e = [0, 1])
            translate(e == 0 ? [LID_O, (D + HOLE_W) / 2, HOLE_Z]
                             : [W - LID_O, (D - HOLE_W) / 2, HOLE_Z])
                rotate(e == 0 ? -90 : 90) recess(HOLE_D) stadium(HOLE_W, HOLE_H);
        // Label recess on the front.
        translate([(W - LABEL_W) / 2, LID_O, LABEL_Z]) recess(LABEL_D)
            translate([0.3, 0]) offset(r = 0.3) square([LABEL_W - 0.6, LABEL_H]);
    }
}

figure() model();
