include <../../../lib/figure.scad>
// @name: Wine Fridge

// Under-counter beverage fridge, 24 W x 24 D x 34 H: a framed glass door
// recess showing shelf ridges with bottle necks pointing out, a vertical
// handle and a vented toe grille. Prints upright: the recess ceiling, shelf
// ridges and bottle necks all have 45° undersides. Real-world inches.
W = 24;  D = 24;  H = 34;
KICK = 4;                          // toe grille height
FRAME = 2;                         // door frame width
GLASS_DP = 1.6;                    // glass recess depth
SHELVES = 5;

// Recess into face y = 0 with a 45° ceiling: (x, z, w, h), depth dp.
module recess(x, z, w, h, dp)
    hull() {
        translate([x, -1, z]) cube([w, 1.01, h]);
        translate([x, 0, z]) cube([w, dp, h - dp]);
    }

// Horizontal V-groove across the front at height z.
module hgroove(x0, x1, z, g = 0.5)
    translate([x0, 0, z]) rotate([45, 0, 0]) cube([x1 - x0, g * sqrt(2), g * sqrt(2)]);

// Bottle neck pointing out of the shelf face (y = yf): 45° frustum.
module neck(x, z, yf)
    translate([x, yf + 0.01, z]) rotate([90, 0, 0])
        cylinder(h = 0.8, r1 = 1.4, r2 = 0.6, $fn = 20);

module model() {
    gx = FRAME + 0.5;  gz = KICK + FRAME;
    gw = W - 2 * gx;   gh = H - 1 - FRAME - gz;
    difference() {
        cbox([W, D, H]);
        if (DETAILED) {
            recess(gx, gz, gw, gh, GLASS_DP);
            // Door outline, and the toe grille slots.
            hgroove(0.4, W - 0.4, KICK - 0.2);
            for (x = [3 : 2 : W - 3]) translate([x, 0, 1])
                hull() {
                    translate([0, -0.5, 0.5]) cube([0.8, 1.1, 1.6]);
                    translate([0, -0.5, 0]) cube([0.8, 0.01, 2.6]);
                }
        } else {
            recess(gx, gz, gw, gh, 0.8);
        }
    }
    if (DETAILED) {
        // Shelf ridges on the back of the glass recess, bottles on each.
        sp = gh / SHELVES;
        for (i = [0 : SHELVES - 1]) {
            z = gz + 1 + i * sp;
            translate([gx, GLASS_DP + 0.01, z]) rotate([90, 0, 90])
                linear_extrude(gw) polygon([[0, -0.6], [-0.6, 0], [-0.6, 0.5], [0, 0.5]]);
            nb = 6;
            for (k = [0 : nb - 1])
                neck(gx + gw * (k + 0.5) / nb, z + 0.5 + 1.5, GLASS_DP);
        }
        // Vertical handle bar beside the glass, 45° undersides.
        hx = W - FRAME + 0.1;
        hull() {
            translate([hx, -1.4, gz + 4]) cbox([mf(1.2), 1.7, gh - 8], bottom = false);
            translate([hx, -0.01, gz + 4 - 1.4]) cube([mf(1.2), 0.3, gh - 8 + 1.4]);
        }
    }
}

figure() model();
