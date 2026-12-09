include <../../../lib/figure.scad>
// @name: Site Marker Plate
// @scales: 50 100

// 10 ft square floor plate marking an objective zone: a thin slab (0.8 mm
// printed) with a raised border and an original abstract pattern of
// concentric octagon rings, four inward-pointing chevrons and a centre
// diamond. Raised parts are 0.4 mm (two layers) and every line is at least
// 0.8 mm wide when printed.
S  = 120;
T  = mm2in(0.8);          // slab thickness
RH = mm2in(0.4);          // raised pattern height
LW = mf(3);               // pattern line width
BW = mf(5);               // border width

// 2D pattern, centred on the origin.
module pattern() {
    // octagon rings
    for (r = DETAILED ? [26, 40] : [34])
        difference() {
            rotate(22.5) circle(r = r / cos(22.5), $fn = 8);
            rotate(22.5) circle(r = (r - LW) / cos(22.5), $fn = 8);
        }
    // chevrons pointing at the centre from each side
    for (a = [0 : 90 : 270]) rotate(a) translate([0, -S / 2 + BW + 4]) {
        cw = 18;  ch = 8;
        polygon([[-cw / 2, 0], [0, ch], [cw / 2, 0], [cw / 2 - LW * 1.2, 0],
                 [0, ch - LW * 1.6], [-cw / 2 + LW * 1.2, 0]]);
    }
    // centre diamond
    rotate(45) square(DETAILED ? 10 : 14, center = true);
    // short tick marks on the diagonals (1:50 only)
    if (DETAILED) for (a = [45 : 90 : 315]) rotate(a) translate([44, -LW / 2]) square([10, LW]);
}

// Raised 2D shape with a stepped top edge (an approximate chamfer).
module raise(h) {
    k = min(h / 3, mm2in(0.15));
    linear_extrude(h - k) children();
    translate([0, 0, h - k - 0.001]) linear_extrude(k + 0.001) offset(delta = -k) children();
}

module model() {
    cbox([S, S, T], c = T / 3);
    translate([0, 0, T - 0.01]) {
        // raised border
        raise(RH + 0.01) difference() {
            translate([T / 3, T / 3]) square([S - 2 * T / 3, S - 2 * T / 3]);
            translate([BW, BW]) square([S - 2 * BW, S - 2 * BW]);
        }
        translate([S / 2, S / 2]) raise(RH + 0.01) pattern();
    }
}

figure() model();
