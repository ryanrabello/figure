include <../../../lib/figure.scad>
// @name: Picnic Table

// Classic 6 ft picnic table with attached benches: 72 in long, about 58 in
// wide and 30 in tall. Real-world inches. Length along x, centred on the
// origin.
//
// Three solid A-frames (both ends and the middle, so the top and benches
// bridge at most about 15 mm at 1:50). Each A-frame is a chamfered solid
// trapezoid with a bench cleat and 45° knee braces under the bench ends;
// at 1:50 it has two openings (45° shoulders, short flat bridges) that
// leave the splayed legs, the bench cleat and the top cleat.

L   = 72;                 // length
TW  = 30;                 // top width
TZ  = 30;                 // table height
T   = mf(2);              // top / bench thickness
BZ  = 18;                 // bench height
BW  = 10;                 // bench width
BY  = 19;                 // bench inner edge (|y|)
FT  = mf(3.5);            // A-frame thickness (x)

FRAME_X = [-L / 2 + 0.5, -FT / 2, L / 2 - 0.5 - FT];

// 2D frame shapes in the (y, z) plane.
OUTER = [[-27.5, -1], [27.5, -1], [14, TZ - T + 0.3], [-14, TZ - T + 0.3]];   // legs + top cleat
CLEAT = [[-BY - BW, BZ - T - 3], [BY + BW, BZ - T - 3],
         [BY + BW, BZ - T + 0.3], [-BY - BW, BZ - T + 0.3]];
function knee(s) = [[s * (BY + BW), BZ - T - 3], [s * 22.7, 6.7], [s * 19, BZ - T - 3]];
LOW_OPEN = [[-23.5, -1], [23.5, -1], [21.1, 4], [12.1, 13], [-12.1, 13], [-21.1, 4]];
UP_OPEN  = [[-15.3, 16], [15.3, 16], [12.9, 21], [8.9, 25], [-8.9, 25], [-12.9, 21]];

// Convex 2D (y, z) shape extruded along x to thickness t, edges chamfered
// by k at both faces (hull of inset and full-size slices).
module cplate(t, k = undef) {
    kk = is_undef(k) ? min(CHAMFER_MM / IN, t / 3) : k;
    hull() {
        for (x = [0, t - 0.01])
            translate([x, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.01)
                offset(delta = -kk) children();
        translate([kk, 0, 0]) rotate([90, 0, 90]) linear_extrude(t - 2 * kk) children();
    }
}
// Matching cutter for a convex opening: widens by k at both faces.
module copen(t, k = undef) {
    kk = is_undef(k) ? min(CHAMFER_MM / IN, t / 3) : k;
    hull() {
        for (x = [-0.01, t]) translate([x, 0, 0]) rotate([90, 0, 90])
            linear_extrude(0.01) offset(delta = kk) children();
        translate([kk, 0, 0]) rotate([90, 0, 90]) linear_extrude(t - 2 * kk) children();
    }
    translate([-1, 0, 0]) rotate([90, 0, 90]) linear_extrude(t + 2) children();
}

module a_frame() {
    difference() {
        union() {
            // flat bottom: the outer plate is not chamfered on the bed
            intersection() {
                cplate(FT) polygon(OUTER);
                translate([-1, -50, 0]) cube([FT + 2, 100, 100]);
            }
            cplate(FT) polygon(CLEAT);
            for (s = [-1, 1]) cplate(FT) polygon(knee(s));
        }
        if (DETAILED) {
            copen(FT) polygon(LOW_OPEN);
            copen(FT) polygon(UP_OPEN);
        }
    }
}

module grooves(w, n, z, depth) {   // lengthwise plank seams
    for (i = [1 : n - 1])
        translate([-L / 2 - 1, -w / 2 + i * w / n - mg(0.5) / 2, z - depth])
            cube([L + 2, mg(0.5), depth + 1]);
}

module model() {
    for (x = FRAME_X) translate([x, 0, 0]) a_frame();
    difference() {
        union() {
            translate([-L / 2, -TW / 2, TZ - T]) cbox([L, TW, T]);
            for (s = [-1, 1])
                translate([-L / 2, s > 0 ? BY : -BY - BW, BZ - T]) cbox([L, BW, T]);
        }
        if (DETAILED) {
            grooves(TW, 5, TZ, mm2in(0.4));
            for (s = [-1, 1]) translate([0, s * (BY + BW / 2), 0]) grooves(BW, 2, BZ, mm2in(0.4));
        }
    }
}

figure() model();
