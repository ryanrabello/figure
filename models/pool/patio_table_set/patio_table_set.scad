include <../../../lib/figure.scad>
// @name: Patio Table Set
// @scales: 50 100

// Round 42 in patio table with four chairs on a thin round plate. The table
// stands on a solid tulip pedestal that flares at 45° to the top, so the
// top needs no support. The chairs are simple blocks: a recessed panel base
// flaring at 45° to the seat, and a slatted back.
PT = mf(1.6);                 // base plate thickness
PLATE_R = 42;
TOP_D = 42;  TOP_Z = 29;  TOP_T = 1.5;
SEAT = [18, 18];  SEAT_Z = 17;  SEAT_T = 2.5;
BACK_H = 34;  BACK_T = 2.5;
CHAIR_R = 27;                 // chair seat centre from the table centre

module chair() {   // centred on x, seat front at y = -SEAT[1]/2, back at +y
    sx = SEAT[0];  sy = SEAT[1];
    translate([-sx / 2, -sy / 2, 0]) {
        // panel base, inset 2 in, flaring at 45° to the seat
        hull() {
            translate([2, 2, 0]) cbox([sx - 4, sy - 4, SEAT_Z - SEAT_T - 2], bottom = false);
            translate([0, 0, SEAT_Z - SEAT_T]) cbox([sx, sy, 0.5], bottom = false);
        }
        translate([0, 0, SEAT_Z - SEAT_T]) cbox([sx, sy, SEAT_T], bottom = false);
        difference() {
            translate([0, sy - BACK_T, SEAT_Z - 0.5]) cbox([sx, BACK_T, BACK_H - SEAT_Z + 0.5]);
            if (DETAILED) for (x = [3 : 3 : sx - 2])   // back slats
                translate([x - mg(1) / 2, sy - BACK_T - 1 + mm2in(0.3), SEAT_Z + 3])
                    cube([mg(1), 1, BACK_H - SEAT_Z - 6]);
        }
    }
}

module table() {
    r = TOP_D / 2;  zb = TOP_Z - TOP_T;
    // foot and column
    cylinder(h = 3, r1 = 10, r2 = 7);
    cylinder(h = zb, r = DETAILED ? 2.5 : 4);
    // tulip flare at 45° under the top
    translate([0, 0, zb - r]) cylinder(h = r, r1 = 0.01, r2 = r);
    translate([0, 0, zb - 0.01]) ccyl(h = TOP_T + 0.01, r = r, bottom = false);
    if (DETAILED) translate([0, 0, TOP_Z - 0.01]) ccyl(h = 1, d = 2.5);  // umbrella hole cap
}

module model() {
    ccyl(h = PT, r = PLATE_R, bottom = false);
    translate([0, 0, PT - 0.01]) {
        table();
        for (a = [0 : 90 : 270]) rotate(a + 45) translate([0, CHAIR_R, 0]) chair();
    }
}

figure() model();
