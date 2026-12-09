include <../../../lib/figure.scad>
// @name: Weight Bench

// Adjustable flat bench, 48 x 12 x 17 in, length along x. A short seat pad
// and a long back pad (split so the back looks like it can incline) sit on
// 45° tapered undersides over a solid spine panel with triangular truss
// windows, on two floor stabilizers. A notched incline ladder and a pop-pin
// knob sit on the spine.
L = 48;  W = 12;  H = 17;
PT = 2;                   // vertical pad edge
TW = 3;                   // width of the pad taper's bottom (= frame tube)
SPINE = max(3, mf(1));
SEAT = 14;  GAP = mg(0.8);
IN45 = (W - TW) / 2;          // taper inset
ZT = H - PT - IN45 - 1;       // bottom of the (shallower than) 45° pad taper

module pad(x0, len) hull() {
    translate([x0, -W / 2, H - PT]) cbox([len, W, PT], c = 0.6, bottom = false);
    translate([x0 + IN45, -TW / 2, ZT]) cbox([len - 2 * IN45, TW, 1], c = 0.4);
}

module model() {
    if (DETAILED) {
        pad(0, SEAT);
        pad(SEAT + GAP, L - SEAT - GAP);
        // spine panel with two 45° triangular windows
        difference() {
            translate([3, -SPINE / 2, 0]) cbox([L - 6, SPINE, ZT + 0.5], c = 0.4, bottom = false);
            for (a = [8, 19, 30]) translate([0, SPINE, 0]) rotate([90, 0, 0])
                linear_extrude(SPINE * 2) polygon([[a, 3.5], [a + 10, 3.5], [a + 5, 8.5]]);
            // incline ladder notches on both faces
            for (x = [30 : 2.4 : 42], y = [-SPINE / 2 - 0.5, SPINE / 2 - mg(0.5) + 0.5])
                translate([x, y, ZT - 2.5]) cube([mg(0.8), mg(0.5), 3]);
        }
        // stabilizer feet
        translate([0, -10, 0]) cbox([4, 20, 3], c = 0.6, bottom = false);
        translate([L - 4, -8.5, 0]) cbox([4, 17, 3], c = 0.6, bottom = false);
        // rear transport wheels, flat-bottomed
        for (y = [-8.5, 8.5 - 2]) translate([L - 1.5, y, 0])
            hull() { translate([0, 1, 1.75]) rotate([-90, 0, 0]) ccyl(h = 2, d = 3.5, c = 0.4);
                     translate([-1, 0, 0]) cbox([2, 2, 0.5], c = 0.2, bottom = false); }
        // seat pop-pin knob, 45° underside
        hull() {
            translate([SEAT - 3, -SPINE / 2 - 1.6, ZT - 2]) cbox([mf(1.6), 2, mf(1.6)], c = 0.3);
            translate([SEAT - 3, -SPINE / 2, ZT - 3.6]) cube([mf(1.6), 0.1, 0.1]);
        }
    } else {
        hull() {
            translate([0, -W / 2, H - PT]) cbox([L, W, PT], bottom = false);
            translate([IN45, -TW / 2, ZT]) cbox([L - 2 * IN45, TW, 1]);
        }
        translate([3, -SPINE / 2, 0]) cbox([L - 6, mf(SPINE), ZT + 0.5], bottom = false);
        translate([0, -9, 0]) cbox([mf(4), 18, mf(3)], bottom = false);
        translate([L - mf(4), -8, 0]) cbox([mf(4), 16, mf(3)], bottom = false);
    }
}

figure() model();
