include <../../../lib/figure.scad>
// @name: Card Table Set (kit)
// @parts: table chair

// Round poker / card table plus a matching chair (print four), real-world
// inches. Separate STLs, no print plate. PART = "all" shows the set.
//
//   table  48 dia, 30 tall: padded rail with cup holders around a recessed
//          felt, on a pedestal whose 45° flare carries the top.
//   chair  18 x 20 x 36 game chair in the dining_chair style: panel legs,
//          45°-topped openings, padded seat and back.

// --- Table -----------------------------------------------------------------
TD = 48;  TH = 30;
TOP_T = 3;                   // rail drum thickness
FELT_D = 36;                 // felt inside the rail
COL_D = 10;                  // pedestal column
BASE_D = 28;

module table() {
    r = TD / 2;  zt = TH - TOP_T;  rc = COL_D / 2;
    // Base disc and column.
    ccyl(h = 2, d = BASE_D, c = 0.6, bottom = false);
    if (DETAILED) translate([0, 0, 1.5]) cylinder(h = 3, r1 = BASE_D / 2 - 3, r2 = rc + 1);
    cylinder(h = zt, r = rc);
    // 45° flare under the top (no overhang).
    translate([0, 0, zt - (r - rc)]) cylinder(h = r - rc, r1 = rc, r2 = r);
    difference() {
        translate([0, 0, zt - 0.01]) ccyl(h = TOP_T + 0.01, d = TD, c = DETAILED ? 1 : undef, bottom = false, $fn = 64);
        // Felt recess.
        fd = DETAILED ? 1 : min(TOP_T - 0.5, max(1, mm2in(0.4)));
        translate([0, 0, TH - fd]) cylinder(h = fd + 1, d = FELT_D, $fn = 64);
        if (DETAILED) {
            // Cup holders in the rail, one per seat pair (8).
            for (i = [0 : 7]) rotate(i * 45 + 22.5) translate([(TD + FELT_D) / 4, 0, TH - 1.2]) cylinder(h = 2, d = 3);
            // Betting line groove on the felt.
            translate([0, 0, TH - 1.4]) difference() {
                cylinder(h = 1, r = 12, $fn = 64);
                translate([0, 0, -1]) cylinder(h = 3, r = 12 - mg(0.8), $fn = 64);
            }
        }
    }
}

// --- Chair -----------------------------------------------------------------
CW = 18;  CD = 20;  CH = 36;
SEAT_Z = 18;  SEAT_T = 2;
SIDE_T = mf(1.5);  BACK_T = mf(1.5);
OPEN_H = 11;  RUNNER = 2;

// Opening cutter in the y-z plane, extruded along x: 45° pointed top.
module opening(y0, w, h, t) {
    translate([-1, 0, 0]) rotate([90, 0, 90]) linear_extrude(t + 2)
        polygon([[y0, RUNNER], [y0 + w, RUNNER], [y0 + w, h - w / 2], [y0 + w / 2, h], [y0, h - w / 2]]);
}

module chair() {
    zs = SEAT_Z - SEAT_T;
    difference() {
        union() {
            for (x = [0, CW - SIDE_T]) translate([x, 0, 0]) cbox([SIDE_T, CD, zs + 0.5], bottom = false);
            translate([0, CD - BACK_T, 0]) cbox([CW, BACK_T, CH], c = DETAILED ? 1 : undef, bottom = false);
        }
        if (DETAILED) {
            for (x = [0, CW - SIDE_T]) translate([x, 0, 0]) opening(3.5, CD - BACK_T - 7, OPEN_H, SIDE_T);
            translate([0, CD, 0]) rotate([0, 0, -90]) opening(3.5, CW - 7, OPEN_H, BACK_T + 2);
        }
    }
    translate([0, 0, zs]) cbox([CW, CD - BACK_T + 0.5, SEAT_T]);
    if (DETAILED) {
        // Padded seat and an upholstered back pad (rests on the seat pad).
        translate([1, 1, SEAT_Z - 0.5]) cbox([CW - 2, CD - BACK_T - 1.5, 2], c = 0.8);
        translate([1.5, CD - BACK_T - 1.6, SEAT_Z - 0.2]) cbox([CW - 3, 2.1, CH - SEAT_Z - 1.8], c = 0.8);
    } else cbox([CW, CD, SEAT_Z]);
}

module assembled() {
    color("SaddleBrown") table();
    for (a = [0 : 90 : 270]) color("DimGray")
        rotate(a) translate([0, -32, 0]) rotate(180) translate([-CW / 2, -CD / 2, 0]) chair();
}

figure()
    if (PART == "all") assembled();
    else if (PART == "table") table();
    else if (PART == "chair") chair();
