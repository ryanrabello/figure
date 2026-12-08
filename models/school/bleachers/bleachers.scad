include <../../../lib/figure.scad>
// @name: Bleachers (3 Row)

// Three-row aluminium bleacher section, 120 in wide, about 72 in deep, with
// a guard rail along the back. Front at y = 0, rows step up toward +y.
// Printed as a solid stepped mass: each tread's nosing has a 45° underside,
// and at 1:50 plank grooves run along each tread and the rail has
// 45°-shouldered openings.
W  = 120;
RD = 24;                  // row depth
RISE = 12;                // rise per row
Z0 = 16;                  // first tread height
ROWS = 3;
PT = 2;                   // plank (tread) thickness
NOSE = 1.5;               // nosing overhang over the riser
RAIL_H = 36;              // guard rail above the top tread
RT = mf(1.5);             // rail thickness

function tz(i) = Z0 + i * RISE;   // tread top of row i

module tread(i) {
    y0 = i * RD;  z = tz(i);
    // Riser block below the tread, set back by NOSE, with a 45° nosing.
    hull() {
        translate([0, y0, z - PT]) cbox([W, RD, PT], bottom = false);
        translate([0, y0 + NOSE, z - PT - 1.3 * NOSE]) cbox([W, RD - NOSE, 0.5], bottom = false);
    }
    translate([0, y0 + NOSE, 0]) cbox([W, ROWS * RD - y0 - NOSE, z - PT + 0.3], bottom = false);
}

module rail() {
    y = ROWS * RD - RT;  z0 = tz(ROWS - 1) - 0.5;  h = RAIL_H + 0.5;
    n = 5;  post = 3;
    bay = (W - post) / n;
    difference() {
        translate([0, y, z0]) cbox([W, RT, h]);
        if (DETAILED) for (i = [0 : n - 1]) {
            x0 = post + i * bay;  x1 = x0 + bay - post;
            zb = z0 + 6;  zt = z0 + h - 4;  s = 5;
            translate([0, y - 1, 0]) rotate([90, 0, 0]) mirror([0, 0, 1]) linear_extrude(RT + 2)
                polygon([[x0, zb], [x1, zb], [x1, zt - s], [x1 - s, zt], [x0 + s, zt], [x0, zt - s]]);
        }
    }
}

module model() {
    difference() {
        union() for (i = [0 : ROWS - 1]) tread(i);
        if (DETAILED) for (i = [0 : ROWS - 1], k = [1 : 2]) {
            // Plank seams: 3 planks per row.
            translate([-1, i * RD + k * RD / 3 - mg(0.5) / 2, tz(i) - mm2in(0.4)])
                cube([W + 2, mg(0.5), 1]);
        }
        // End caps: a shallow seam 2 in in from each end.
        if (DETAILED) for (x = [2, W - 2 - mg(0.5)]) for (i = [0 : ROWS - 1])
            translate([x, i * RD - 1, tz(i) - mm2in(0.4)]) cube([mg(0.5), RD + 2, 1]);
    }
    rail();
}

figure() model();
