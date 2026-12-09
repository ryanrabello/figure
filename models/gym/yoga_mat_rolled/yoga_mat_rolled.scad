include <../../../lib/figure.scad>
// @name: Yoga Mats
// @scales: 50

// A flat yoga mat (68 x 24 in, thickened to the 0.8 mm minimum) with a
// short stack of five rolled mats (6 in diameter, 24 in long) at one end:
// three on the mat, two nested on top. The bottom rolls fill straight down
// below their 45° tangent points, and each upper roll is hulled to the
// rolls beneath it, so the valleys under it are solid and no surface
// overhangs more than 45°. The ends show a debossed roll ring and core.
ML = 68;  MW = 24;  MT = mf(0.25);
R = 3;  N = 3;  X0 = 2;
C = 0.4;

function bc(i) = [X0 + R + 2 * R * i, MT + R];
function tc(i) = [X0 + 2 * R + 2 * R * i, MT + R + R * sqrt(3)];

// The section is a union of convex pieces; each is extruded with 45°
// chamfered ends (hull of a full and an inset copy).
module piece(j) {
    k = R * sqrt(0.5);
    if (j < N) hull() {
        translate(bc(j)) circle(r = R);
        translate([bc(j)[0] - k, MT - 0.01]) square([2 * k, 0.1]);
    } else if (j < 2 * N - 1) translate([bc(j - N)[0], MT - 0.01]) square([2 * R, R + 0.01]);
    else {
        i = floor((j - 2 * N + 1) / 2);  side = (j - 2 * N + 1) % 2;
        hull() { translate(tc(i)) circle(r = R); translate(bc(i + side)) circle(r = R); }
    }
}
NP = 2 * N - 1 + 2 * (N - 1);

module rolls() for (j = [0 : NP - 1]) hull() {
    translate([0, 0, C]) linear_extrude(MW - 2 * C) piece(j);
    linear_extrude(MW) offset(delta = -C) piece(j);
}

module end_marks(c) translate([c[0], c[1]]) {
    difference() { circle(r = R - 1); circle(r = R - 1 - mg(0.8)); }
    circle(r = 0.7);
}

module model() {
    cbox([ML, MW, MT], c = 0.25, bottom = false);
    translate([0, MW, 0]) rotate([90, 0, 0]) difference() {
        rolls();
        for (z = [-1, MW - 0.6]) translate([0, 0, z]) linear_extrude(1.6) {
            for (i = [0 : N - 1]) end_marks(bc(i));
            for (i = [0 : N - 2]) end_marks(tc(i));
        }
    }
    // texture lines across the flat mat
    for (x = [X0 + 2 * R * N + 6 : 6 : ML - 4]) translate([x, 2, MT - 0.01]) cbox([mf(1.2), MW - 4, 0.3], c = 0.1, bottom = false);
}

figure() model();
