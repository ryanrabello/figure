include <../../../lib/figure.scad>
// @name: Classroom Activity Table

// 60 x 30 kids' activity table, 26 in high, on two panel legs with pointed
// (45°) openings and a stiffening web under the top's centre line.
// Printed upside down (top on the bed) so the top never bridges between the
// legs; previews render it upright.
W = 60;  D = 30;  H = 26;
T  = mf(1.25);         // top thickness
LT = mf(2);            // panel leg thickness (x)
LX = 4;                // leg inset from the ends
LY = 3;                // leg inset from the long edges
RUNNER = 2.5;          // solid foot strip below the opening

module upside_down(d, h) {
    if (PREVIEW) children();
    else translate([0, d, h]) rotate([180, 0, 0]) children();
}

module leg() {
    ld = D - 2 * LY;
    difference() {
        translate([0, LY, 0]) cbox([LT, ld, H - T + 0.5], bottom = false);
        if (DETAILED) {
            w = ld - 8;
            translate([-1, 0, 0]) rotate([90, 0, 90]) linear_extrude(LT + 2)
                polygon([[LY + 4, RUNNER], [LY + 4 + w, RUNNER], [LY + 4 + w, 14 - w / 2],
                         [LY + 4 + w / 2, 14], [LY + 4, 14 - w / 2]]);
        }
    }
    // Glides: a wider foot pad at both ends of the runner.
    if (DETAILED) for (y = [LY - 0.5, D - LY - 2.5])
        translate([-0.5, y, 0]) cbox([LT + 1, 3, 1.2], bottom = false);
}

module model() upside_down(D, H) {
    // Top with a thick edge band (laminate top look at 1:50).
    translate([0, 0, H - T]) cbox([W, D, T]);
    if (DETAILED) difference() {
        translate([0.5, 0.5, H - T - 1]) cbox([W - 1, D - 1, 1.5]);
        translate([2.5, 2.5, H - T - 2]) cube([W - 5, D - 5, 2]);
    }
    for (x = [LX, W - LX - LT]) translate([x, 0, 0]) leg();
    // Centre web between the legs.
    translate([LX + LT - 0.5, D / 2 - mf(1) / 2, H - T - 4]) cbox([W - 2 * (LX + LT) + 1, mf(1), 4.5]);
}

figure() model();
