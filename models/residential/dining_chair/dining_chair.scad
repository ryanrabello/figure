include <../../../lib/figure.scad>
// @name: Dining Chair

// 18 x 20 x 34 dining chair with panel legs: two side panels and a back
// panel that rises into the chair back. Openings have 45° tops.
W = 18;  D = 20;  H = 34;
SEAT_Z = 18;              // seat top
SEAT_T = 2;
SIDE_T = mf(1.5);
BACK_T = mf(1.5);
OPEN_H = 11;              // side openings: height to the 45° peak
RUNNER = 2;               // solid runner below the openings (sled base)

// Arch-like opening cutter in the y-z plane, extruded along x: flat sides
// and a 45° pointed top (prints without support).
module opening(y0, w, h, t) {
    translate([-1, 0, 0]) rotate([90, 0, 90]) linear_extrude(t + 2)
        polygon([[y0, RUNNER], [y0 + w, RUNNER], [y0 + w, h - w / 2], [y0 + w / 2, h], [y0, h - w / 2]]);
}

module model() {
    zs = SEAT_Z - SEAT_T;
    difference() {
        union() {
            for (x = [0, W - SIDE_T]) translate([x, 0, 0]) cbox([SIDE_T, D, zs + 0.5], bottom = false);
            translate([0, D - BACK_T, 0]) cbox([W, BACK_T, H], c = DETAILED ? 1 : undef, bottom = false);
        }
        if (DETAILED) {
            // Side openings.
            for (x = [0, W - SIDE_T])
                translate([x, 0, 0]) opening(3.5, D - BACK_T - 7, OPEN_H, SIDE_T);
            // Back openings: below the seat, and a slot in the chair back.
            translate([0, D, 0]) rotate([0, 0, -90]) opening(3.5, W - 7, OPEN_H, BACK_T + 2);
            translate([3.5, D - BACK_T - 1, SEAT_Z + 5]) cube([W - 7, BACK_T + 2, 7]);
        }
    }
    // Seat (with a pad at 1:50).
    translate([0, 0, zs]) cbox([W, D - BACK_T + 0.5, SEAT_T]);
    if (DETAILED) translate([1, 1, SEAT_Z - 0.5]) cbox([W - 2, D - BACK_T - 1.5, 1.5], c = 0.7);
    else translate([0, 0, 0]) cbox([W, D, SEAT_Z]);
}

figure() model();
