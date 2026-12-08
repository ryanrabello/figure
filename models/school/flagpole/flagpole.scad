include <../../../lib/figure.scad>
// @name: Flagpole
// @scales: 50 100

// 25 ft tapered flagpole on a square concrete base, with a ball finial and
// a 5 ft flag hanging limp. Real-world inches, pole at the origin, flag
// toward +x. The flag is a panel (>= 0.8 mm) whose top edge droops at 45°
// and whose bottom edge rises at 45° from the pole, so it grows out of the
// pole without support.
POLE_H = 300;             // 25 ft
D0 = 5;  D1 = 3;          // pole diameter at the base / top
BASE = [30, 30, 6];       // concrete pad
FT = mf(1);               // flag thickness
FLAG_HOIST = 60;          // flag length along the pole
FLAG_OUT = 18;            // how far the limp flag stands off the pole
BALL = 6;

module model() {
    // Concrete pad with a collar.
    translate([-BASE[0] / 2, -BASE[1] / 2, 0]) cbox(BASE, c = 1);
    translate([0, 0, BASE[2] - 0.5]) ccyl(h = 4.5, d = 12, c = 1.5);
    // Tapered pole.
    pd1 = max(D1, mf(1));  pd0 = max(D0, pd1);
    translate([0, 0, BASE[2]]) cylinder(h = POLE_H - BASE[2], d1 = pd0, d2 = pd1);
    // Truck and ball finial (a 45° cone under the ball).
    zt = POLE_H;
    translate([0, 0, zt - 0.5]) ccyl(h = 2, d = max(pd1 + 1, mf(1)));
    hull() {
        translate([0, 0, zt + 1 + BALL / 2]) sphere(d = BALL, $fn = 24);
        translate([0, 0, zt + 1 + BALL / 2 - BALL / 2 * 1.414]) cylinder(h = 0.01, d = 0.01);
    }
    // Flag: top edge droops at 45°, bottom edge rises at 45° toward the fly.
    zf = zt - 2;              // top of the hoist
    zb = zf - FLAG_HOIST;     // bottom of the hoist
    w = FLAG_OUT;
    pts = [[0, zf], [w, zf - w], [w, zb + w], [0, zb]];
    difference() {
        hull() {   // chamfered panel
            translate([0, FT / 2 - 0.3, 0]) rotate([90, 0, 0]) linear_extrude(FT - 0.6) polygon(pts);
            translate([0, FT / 2, 0]) rotate([90, 0, 0]) linear_extrude(FT) offset(delta = -0.3) polygon(pts);
        }
        // Canton (union field) as a shallow recess on both faces at 1:50.
        if (DETAILED) for (s = [-1, 1])
            translate([pd1 / 2 + 1, s * FT / 2, 0]) rotate([90, 0, 0])
                linear_extrude(2 * mm2in(0.3), center = true)
                polygon([[0, zf - 3.5], [w - 6, zf - w + 2.5], [w - 6, zf - w - 10], [0, zf - 3.5 - 18]]);
    }
}

figure() model();
