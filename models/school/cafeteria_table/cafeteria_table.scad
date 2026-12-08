include <../../../lib/figure.scad>
// @name: Cafeteria Table

// Folding cafeteria table with attached bench seats on both sides: 96 in
// long, 30 in top at 29 in, 11 in benches at 17 in, about 58 in overall.
// Length along x, centred on y = 0. Five solid cross frames (both ends,
// the centre fold frame and two intermediate frames) carry the top and
// benches, so they bridge at most about 11 mm at 1:50. At 1:50 each frame
// has 45°-roofed openings that leave a centre post, bench legs and cleats,
// and a fold seam crosses the top and benches at mid-length.
L   = 96;
TW  = 30;  TZ = 29;       // top width / height
BW  = 11;  BZ = 17;       // bench width / height
BY  = 18;                 // bench inner edge (|y|)
T   = mf(1.5);            // top and bench thickness
FT  = mf(2);              // frame thickness (x)
YO  = BY + BW;            // overall half-width

FRAME_X = [0.5, L / 4 - FT / 2, L / 2 - FT / 2, 3 * L / 4 - FT / 2, L - 0.5 - FT];

// Convex 2D (y, z) shape extruded along x to thickness t, edges chamfered.
module cplate(t, k = undef) {
    kk = is_undef(k) ? min(CHAMFER_MM / IN, t / 3) : k;
    hull() {
        for (x = [0, t - 0.01])
            translate([x, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.01)
                offset(delta = -kk) children();
        translate([kk, 0, 0]) rotate([90, 0, 90]) linear_extrude(t - 2 * kk) children();
    }
}
module copen(t) translate([-1, 0, 0]) rotate([90, 0, 90]) linear_extrude(t + 2) children();

LOWER = [[-YO, -1], [YO, -1], [YO, BZ - T + 0.3], [-YO, BZ - T + 0.3]];
UPPER = [[-BY + 1, BZ - T], [BY - 1, BZ - T], [TW / 2 - 1.5, TZ - T + 0.3], [-TW / 2 + 1.5, TZ - T + 0.3]];
function low_open(s) = [for (p = [[4, -1], [YO - 3.5, -1], [YO - 3.5, 4], [YO - 8.5, 9], [9, 9], [4, 4]]) [s * p[0], p[1]]];
function up_open(s)  = [for (p = [[3.5, BZ - T + 2.5], [11, BZ - T + 2.5], [11.8, 21.5], [10, 24], [5.5, 24], [3.5, 22]]) [s * p[0], p[1]]];

module frame() {
    difference() {
        intersection() {
            union() { cplate(FT) polygon(LOWER); cplate(FT) polygon(UPPER); }
            translate([-1, -YO - 1, 0]) cube([FT + 2, 2 * YO + 2, TZ]);
        }
        if (DETAILED) for (s = [-1, 1]) {
            copen(FT) polygon(low_open(s));
            copen(FT) polygon(up_open(s));
        }
    }
}

module seam(y0, w, z) translate([L / 2 - mg(0.5) / 2, y0 - 1, z - mm2in(0.4)]) cube([mg(0.5), w + 2, 1]);

module model() {
    for (x = FRAME_X) translate([x, 0, 0]) frame();
    difference() {
        union() {
            translate([0, -TW / 2, TZ - T]) cbox([L, TW, T]);
            for (s = [-1, 1]) translate([0, s > 0 ? BY : -YO, BZ - T]) cbox([L, BW, T]);
        }
        if (DETAILED) {
            seam(-TW / 2, TW, TZ);
            for (s = [-1, 1]) seam(s > 0 ? BY : -YO, BW, BZ);
        }
    }
}

figure() model();
