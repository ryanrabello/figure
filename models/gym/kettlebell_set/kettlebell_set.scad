include <../../../lib/figure.scad>
// @name: Kettlebell Set

// Four kettlebells (about 8, 12, 16 and 24 kg) in a row on a low rubber-
// topped platform, 44 x 12 in. Each body is a sphere whose lower part
// becomes a 45° cone onto a flat foot; the handle is two upright horns
// and a short grip bridging between them.
PL = [44, 12, 2.5];           // platform
RS = [3.0, 3.5, 4.0, 4.6];    // body radii, small to large
GAPX = 3;
HT = mf(1.4);                 // handle thickness

function xc(i) = i == 0 ? 3 + RS[0] : xc(i - 1) + RS[i - 1] + GAPX + RS[i];

module rod(a, b, t = HT) hull() {
    translate(a) sphere(d = t, $fn = 16);
    translate(b) sphere(d = t, $fn = 16);
}

module bell(r) {
    k = r * sqrt(0.5);
    c = k + 0.4;                  // sphere centre above the foot
    hull() {
        translate([0, 0, c]) sphere(r = r);
        ccyl(h = c, r = k, c = 0.3, bottom = false);
    }
    if (DETAILED) {
        hx = r * 0.62;  ztop = c + r * 1.75;
        for (s = [-1, 1]) rod([s * hx, 0, c + r * 0.55], [s * hx * 0.9, 0, ztop]);
        rod([-hx * 0.9, 0, ztop], [hx * 0.9, 0, ztop]);
    } else {
        translate([-r * 0.6, -mf(1) / 2, c]) cbox([r * 1.2, mf(1), r * 1.6]);
    }
}

module model() {
    translate([0, -PL[1] / 2, 0]) difference() {
        cbox(PL, c = 0.6, bottom = false);
        // rubber mat seams
        if (DETAILED) for (x = [PL[0] / 3, 2 * PL[0] / 3]) translate([x - mg(0.6) / 2, -1, PL[2] - 0.4]) cube([mg(0.6), PL[1] + 2, 1]);
    }
    for (i = [0 : 3]) translate([xc(i), 0, PL[2] - 0.01]) rotate(i % 2 ? 12 : -10) bell(RS[i]);
}

figure() model();
