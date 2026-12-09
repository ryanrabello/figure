include <../../../lib/figure.scad>
// @name: Hot Tub

// 8 x 8 ft square above-ground spa, 36 in tall: a paneled cabinet skirt,
// a 6 in cover-edge rim, a ring of seats stepping down from the rim and a
// flat water surface 6 in below the rim top (for swimmer figures). An entry
// step sits at the front (y = 0).
S = 96;  H = 36;
RIM = 6;                         // cover-edge rim width
SEAT = 16;                       // seat ledge width
SEAT_Z = H - 3;                  // seats, 3 in below the rim
WATER_Z = H - max(6, mm2in(0.8));
STEP = [36, 14, 14];             // entry step
K = ch([S, S, H]);

module rsq(s, r) { translate([r, r]) offset(r = r) square([s - 2 * r, s - 2 * r]); }

module model() {
    difference() {
        translate([0, STEP[1], 0]) cbox([S, S, H], bottom = false);
        // seat well, chamfered at the rim
        translate([0, STEP[1], 0]) {
            hull() {
                translate([RIM, RIM, SEAT_Z]) linear_extrude(H - SEAT_Z - K) rsq(S - 2 * RIM, 10);
                translate([RIM - K, RIM - K, H - 0.01]) linear_extrude(1) rsq(S - 2 * RIM + 2 * K, 10 + K);
            }
            // water well inside the seats
            o = RIM + SEAT;
            translate([o, o, WATER_Z]) linear_extrude(H) rsq(S - 2 * o, 8);
            if (DETAILED) {
                g = mg(1);  d = mm2in(0.4);
                // seat dividers across the ledge
                for (t = [S / 3, 2 * S / 3]) {
                    translate([t - g / 2, RIM - 1, SEAT_Z - d]) cube([g, SEAT + 1.01, 1]);
                    translate([t - g / 2, S - RIM - SEAT, SEAT_Z - d]) cube([g, SEAT + 1.01, 1]);
                    translate([RIM - 1, t - g / 2, SEAT_Z - d]) cube([SEAT + 1.01, g, 1]);
                    translate([S - RIM - SEAT, t - g / 2, SEAT_Z - d]) cube([SEAT + 1.01, g, 1]);
                }
                // cabinet skirt panels: vertical grooves on every side
                for (t = [12 : 12 : S - 12]) {
                    translate([t - g / 2, -1 + d, 3]) cube([g, 1, H - RIM - 6]);   // front
                    translate([t - g / 2, S - d, 3]) cube([g, 1, H - RIM - 6]);    // back
                    translate([-1 + d, t - g / 2, 3]) cube([1, g, H - RIM - 6]);   // left
                    translate([S - d, t - g / 2, 3]) cube([1, g, H - RIM - 6]);    // right
                }
                // band under the rim
                translate([-1, -1, H - RIM - 2]) difference() {
                    cube([S + 2, S + 2, g]);
                    translate([1 + d, 1 + d, -1]) cube([S - 2 * d, S - 2 * d, g + 2]);
                }
            }
        }
    }
    // entry step at the front
    translate([(S - STEP[0]) / 2, 0, 0]) cbox([STEP[0], STEP[1] + 1, STEP[2]], bottom = false);
}

figure() model();
