include <../../../lib/figure.scad>
// @name: Dining Table (8-Seat)

// 96 x 42 x 30 dining table on two trestles. Each trestle is a panel
// column on a wide foot whose head flares out at 45° under the top, so the
// top's overhangs print without support and the span between the trestles
// is a short bridge.
L = 96;  W = 42;  H = 30;
TOP_T = mf(1.5);
FL    = 12;                        // 45° flare of each trestle head
COL_T = 3;                           // column thickness (x)
TX    = FL + 1.5;                    // column start from each end (x)
COL_W = W - 4 - 2 * FL;              // column width (y)
FOOT  = [10, W - 8, 2.5];            // foot block

module trestle() {
    zt = H - TOP_T;
    yc = (W - COL_W) / 2;
    // Foot.
    translate([COL_T / 2 - FOOT[0] / 2, (W - FOOT[1]) / 2, 0]) cbox(FOOT);
    // Column.
    translate([0, yc, 0]) cbox([COL_T, COL_W, zt - FL + 0.5], bottom = false);
    // Head: 45° flare from the column to the underside of the top.
    hull() {
        translate([0, yc, zt - FL]) cube([COL_T, COL_W, 0.01]);
        translate([-FL, 2, zt - 0.01]) cube([COL_T + 2 * FL, W - 4, 0.02]);
    }
}

module model() {
    for (x = [TX, L - TX - COL_T]) translate([x, 0, 0]) trestle();
    translate([0, 0, H - TOP_T]) cbox([L, W, TOP_T]);
}

figure() model();
