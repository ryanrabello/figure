include <../../../lib/figure.scad>
// @name: Pool Ladder
// @scales: 50 100

// In-ground pool ladder on a chunk of coping: two handrails rise from the
// deck, curve over the coping and drop into the water (the water surface is
// 6 in below the coping, like the pools). Each rail bends from vertical to
// 45° and the two 45° runs meet at the top, so the bend's underside never
// overhangs more than 45°. A tread shows at the waterline between the rails.
SW = 40;                             // chunk width (x)
DECK = 24;  POOL = 30;               // deck (y < 0) and water (y > 0) depth
WZ = max(3, mm2in(1.2));             // water surface height
TOP = WZ + max(6, mm2in(0.8));       // coping top
RD = mf(1.9);                        // rail diameter
RX = [10, 30];                       // rail positions (x)
YD = -12;  YP = 8;                   // deck leg and pool leg (y)
Z1 = TOP + 22;                       // where the bend starts

// Rail centre line in the (y, z) plane.
function rail_path() =
    let(c = (YD + YP) / 2, r = 6, h = (c - YD - r * (1 - cos(45))))
    concat([[YD, TOP - 1]],
           [for (a = [180 : -9 : 135]) [YD + r + r * cos(a), Z1 + r * sin(a)]],
           [[c, Z1 + r * sin(45) + h]],
           [for (a = [45 : -9 : 0]) [YP - r + r * cos(a), Z1 + r * sin(a)]],
           [[YP, WZ - 1]]);

module stroke(p, d) {
    for (i = [0 : len(p) - 2]) hull() {
        translate(p[i]) circle(d = d, $fn = 16);
        translate(p[i + 1]) circle(d = d, $fn = 16);
    }
}

module model() {
    k = CHAMFER_MM / IN;
    difference() {
        translate([0, -DECK, 0]) cbox([SW, DECK + POOL, TOP], bottom = false);
        hull() {
            translate([-1, 0, WZ]) cube([SW + 2, POOL + 1, TOP - WZ - k]);
            translate([-1, -k, TOP - 0.01]) cube([SW + 2, POOL + 1, 1]);
        }
        if (DETAILED)   // coping groove 12 in back from the edge
            translate([-1, -12 - mg(1), TOP - mm2in(0.3)]) cube([SW + 2, mg(1), 1]);
    }
    for (x = RX) translate([x, 0, 0]) {
        rotate([90, 0, 90]) linear_extrude(RD, center = true) stroke(rail_path(), RD);
        // escutcheon plate where the rail meets the deck
        if (DETAILED) translate([0, YD, TOP - 0.01]) ccyl(h = 0.8, d = 4.5, bottom = false);
    }
    // tread at the waterline, between the pool legs
    translate([RX[0], YP - 3, WZ - 0.01]) cbox([RX[1] - RX[0], 6, mf(1.2)], bottom = false);
}

figure() model();
