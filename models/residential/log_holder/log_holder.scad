include <../../../lib/figure.scad>
// @name: Log Holder

// Steel log rack, about 20 W x 24 D x 25 H: two end hoops (posts, floor
// rail, top rail) holding a stack of firewood. Logs lie along x in rows of
// 4 and 3, each resting in the notch of the two below it; neighbouring logs
// overlap slightly so contact lines are fused and the round undersides only
// span the tiny voids between logs. Real-world inches.
LOG_D = 5;  LOG_L = 18;
S = LOG_D * 0.94;                   // centre spacing (slight fuse overlap)
ROWS = 5;                           // 4, 3, 4, 3, 4
SINK = 0.5;                         // bottom row sunk into the floor (flat)
BAR = mf(1.6);                      // steel section
HOOP_X = [1.5, LOG_L - 1.5 - BAR];  // end hoops
RW = 3 * S + LOG_D;                 // stack width (4-log row)
DEPTH = RW + 2 * BAR - 0.6;

function rz(k) = LOG_D / 2 - SINK + k * S * sqrt(3) / 2;
TOP = rz(ROWS - 1) + LOG_D / 2;

// Log k in row r: lengths and diameters vary a little for a natural look.
module log(i, k) {
    dl = [0, 0.6, -0.4, 0.9, -0.7, 0.3, -0.2][(i * 3 + k) % 7];
    dd = [0, -0.25, 0.15, -0.1][(i + 2 * k) % 4];
    translate([dl / 2 - 0.4, 0, 0]) rotate([0, 90, 0])
        cylinder(h = LOG_L + 0.8 - abs(dl), d = LOG_D + dd, $fn = DETAILED ? 20 : 12);
}

// Fill under a log from 45° on one side to 45° on the other: down to a V
// tip inside the two logs below (rows above the first), or straight down to
// the floor (first row). Its faces are 45° or vertical, and it only shows as
// a sliver at the log ends, where real contact lines are.
module filler(k, zc) {
    a = LOG_D / 2 * 0.98 / sqrt(2);
    translate([1.2, 0, 0]) rotate([90, 0, 90]) linear_extrude(LOG_L - 2.4)
        if (k == 0) translate([-a, -zc]) square([2 * a, zc - a]);
        else polygon([[-a, -a], [a, -a], [0, -2 * a]]);
}

module model() {
    y0 = BAR - 0.3;                   // first log edge
    if (!DETAILED) {
        translate([HOOP_X[0], y0, 0]) cbox([HOOP_X[1] - HOOP_X[0] + BAR, RW, TOP]);
    } else intersection() {
        // Clip everything at the floor so the bottom row sits flat.
        translate([-5, -5, 0]) cube([LOG_L + 10, DEPTH + 10, TOP + 10]);
        union() for (k = [0 : ROWS - 1]) {
            n = k % 2 == 0 ? 4 : 3;
            for (i = [0 : n - 1])
                translate([0, y0 + LOG_D / 2 + (k % 2) * S / 2 + i * S, rz(k)]) {
                    log(i, k);
                    filler(k, rz(k));
                }
        }
    }
    // End hoops: floor rail, two posts and a top rail resting on the stack.
    for (x = HOOP_X) translate([x, 0, 0]) {
        cbox([BAR, DEPTH, BAR], bottom = false);
        for (y = [0, DEPTH - BAR]) translate([0, y, 0]) cbox([BAR, BAR, TOP + BAR], bottom = false);
        translate([0, 0, TOP - 0.2]) cbox([BAR, DEPTH, BAR + 0.2]);
    }
    // Two floor runners joining the hoops under the stack.
    for (y = [y0 + LOG_D / 2 - BAR / 2, y0 + LOG_D / 2 + 3 * S - BAR / 2])
        translate([HOOP_X[0], y, 0]) cbox([HOOP_X[1] - HOOP_X[0] + BAR, BAR, 0.9], bottom = false);
}

figure() model();
