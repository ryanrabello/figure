include <../../../lib/figure.scad>
// @name: Student Desk

// 24 x 18 x 28 student desk with an open book box under the top. Front
// (student side) at y = 0. Two panel legs with pointed (45°) openings carry
// the book box and the top; the box floor and the top only bridge the
// 20 in between the legs.
W = 24;  D = 18;  H = 28;
TOP_T = mf(1.25);
LEG_T = mf(1.5);
LEG_IN = 1;               // leg inset from the top's edges
BOX_Z = 21;               // book box floor (underside)
BOX_T = mf(0.75);         // book box floor / back thickness
RUNNER = 2.5;             // solid strip below the leg openings

// Pointed-arch opening in the y-z plane, cut through a panel of thickness t
// along x.
module opening(y0, w, z0, h, t) {
    translate([-1, 0, 0]) rotate([90, 0, 90]) linear_extrude(t + 2)
        polygon([[y0, z0], [y0 + w, z0], [y0 + w, h - w / 2], [y0 + w / 2, h], [y0, h - w / 2]]);
}

module model() {
    zt = H - TOP_T;
    ly = LEG_IN;  ld = D - 2 * LEG_IN;
    if (DETAILED) {
        // Panel legs.
        for (x = [LEG_IN, W - LEG_IN - LEG_T]) translate([x, 0, 0]) difference() {
            translate([0, ly, 0]) cbox([LEG_T, ld, zt + 0.5], bottom = false);
            opening(ly + 3, ld - 6, RUNNER, BOX_Z - 2.5, LEG_T);
        }
        // Book box: floor and back between the legs (open toward the student).
        bx = LEG_IN + LEG_T - 0.5;  bw = W - 2 * (LEG_IN + LEG_T) + 1;
        translate([bx, ly + 1, BOX_Z]) cbox([bw, ld - 1, BOX_T]);
        translate([bx, D - LEG_IN - BOX_T, BOX_Z]) cbox([bw, BOX_T, zt - BOX_Z + 0.5]);
        // Front lip of the box, recessed under the top.
        translate([bx, ly + 1, BOX_Z]) cbox([bw, BOX_T, 2.5]);
        // Foot rail between the legs at the back.
        translate([bx, D - LEG_IN - 4, 0]) cbox([bw, mf(1.5), 4], bottom = false);
        // Top with a pencil groove near the back edge.
        difference() {
            translate([0, 0, zt]) cbox([W, D, TOP_T]);
            translate([3, D - 3.5, H - mm2in(0.4)]) cube([W - 6, mg(0.8), 1]);
        }
    } else {
        // Abstract: solid legs, solid book box, top.
        for (x = [LEG_IN, W - LEG_IN - LEG_T])
            translate([x, ly, 0]) cbox([LEG_T, ld, zt + 0.5], bottom = false);
        translate([LEG_IN + 0.5, ly + 1, BOX_Z]) cbox([W - 2 * LEG_IN - 1, ld - 1, zt - BOX_Z + 0.5]);
        translate([0, 0, zt]) cbox([W, D, TOP_T]);
    }
}

figure() model();
