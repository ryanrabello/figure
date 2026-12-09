include <../../../lib/figure.scad>
// @name: Rectangular Pool
// @scales: 50 100 200

// 16 x 32 ft in-ground pool shown as a slab: a 3 ft coping/deck border
// around a flat water surface recessed 6 in below the coping top. Corner
// entry steps (quarter-round, wedding-cake style) step down into the water
// at the shallow end (y = 0). Overall 22 x 38 ft (134 x 232 mm at 1:50, so
// it needs a 235 mm or larger bed). The water is flat so swimmer figures
// stand on it.
PW = 192;  PL = 384;          // pool (water) size
DECK = 36;                    // deck border
W = PW + 2 * DECK;  L = PL + 2 * DECK;
WZ = max(3, mm2in(1.2));      // water surface height (slab under the water)
REC = max(6, mm2in(0.8));     // water below the coping top
TOP = WZ + REC;
R = 12;                       // pool corner radius
K = ch([W, L, TOP]);          // edge chamfer

module pool2d(o = 0) {
    translate([DECK + R, DECK + R]) offset(r = R + o) square([PW - 2 * R, PL - 2 * R]);
}

module model() {
    difference() {
        cbox([W, L, TOP], bottom = false);
        // water recess with a chamfered coping edge
        hull() {
            translate([0, 0, WZ]) linear_extrude(REC - K) pool2d();
            translate([0, 0, TOP - 0.01]) linear_extrude(1) pool2d(K);
        }
        if (DETAILED) {
            g = mg(1);  d = mm2in(0.3);
            // coping band: groove 12 in out from the water's edge
            translate([0, 0, TOP - d]) linear_extrude(1)
                difference() { pool2d(12 + g); pool2d(12); }
            // skimmer lid on the deep-end coping
            translate([DECK + PW - 30, DECK + PL + 4, TOP - d]) cube([16, 12, 1]);
        }
    }
    // corner entry steps at the shallow end
    if (DETAILED) intersection() {
        translate([0, 0, WZ - 0.01]) linear_extrude(REC) pool2d();
        for (i = [1:3]) {
            translate([DECK, DECK, 0])
                cylinder(r = 18 * (4 - i) + 6, h = WZ + REC * (1 - i / 4), $fn = 64);
        }
    }
}

figure() model();
