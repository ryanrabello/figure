include <../../../lib/figure.scad>
// @name: Bar Cart

// Two-tier bar cart, 30 W x 16 D x 34 H: end frames with a handle on top,
// two rimmed trays bridging between them, disc wheels, and bottles and
// glasses standing on the trays. Prints upright: the trays are short
// bridges between the end frames and the wheels have flat-bottomed octagon
// profiles (45° flanks); a brim helps, as only the wheels touch the bed. Real-world inches.
W = 30;  D = 16;  H = 34;
POST = mf(1.6);
WHEEL_D = 4;  WHEEL_T = mf(2);
TRAY_T = 1.2;  RIM = mf(1.2);  RIM_H = 1.2;
TRAY_Z = [8, 28];                         // tray undersides
HANDLE_Z = H - POST;

// Wheel: a disc in the x-z plane at (x, y), flat bottom on the floor.
// Sunk 0.5 into the floor for a wider flat (bed contact).
module wheel(x, y)
    intersection() {
        translate([x, y + WHEEL_T / 2, WHEEL_D / 2 - 0.5]) rotate([90, 0, 0])
            rotate(22.5) cylinder(h = WHEEL_T, d = WHEEL_D / cos(22.5), center = true, $fn = 8);
        translate([x - WHEEL_D, y - 1, 0]) cube([2 * WHEEL_D, WHEEL_T + 2, WHEEL_D]);
    }

module tray(z) translate([POST - 0.2, 0, z]) {
    tw = W - 2 * POST + 0.4;
    cbox([tw, D, TRAY_T], bottom = false);
    if (DETAILED) difference() {           // gallery rim
        cbox([tw, D, TRAY_T + RIM_H]);
        translate([0.5, RIM, TRAY_T]) cube([tw - 1, D - 2 * RIM, RIM_H + 1]);
    }
}

// Bottle: body, 45° shoulder, neck >= mf(), 45° lip.
module bottle(d, hb, h, square = false) {
    nd = mf(1.2);
    if (square) translate([-d / 2, -d / 2, 0]) cbox([d, d, hb], bottom = false);
    else ccyl(hb, d = d, bottom = false, c = 0.3);
    translate([0, 0, hb - 0.3]) cylinder(h = (d - nd) / 2 + 0.3, d1 = d - 0.2, d2 = nd);
    cylinder(h = h - 0.4, d = nd);
    translate([0, 0, h - 1.2]) cylinder(h = 0.41, d1 = nd, d2 = nd + 0.4);
    translate([0, 0, h - 0.8]) ccyl(0.8, d = nd + 0.4, bottom = false, c = 0.2);
}

module tumbler(d = 2.6, h = 3.4)
    difference() {
        ccyl(h, d = d, bottom = false, c = 0.3);
        translate([0, 0, h - 0.6]) cylinder(h = 1, d = d - mf(0.8));
    }

module model() {
    // End frames: posts from the wheels to the handle rail, joined by rails
    // at each tray.
    for (x = [0, W - POST]) translate([x, 0, 0]) {
        for (y = [0.4, D - POST - 0.4]) translate([0, y, WHEEL_D * 0.6])
            cbox([POST, POST, HANDLE_Z - WHEEL_D * 0.6 + 0.2], bottom = false);
        for (z = TRAY_Z) translate([0, 0.4, z - 1.5]) cbox([POST, D - 0.8, 1.5 + TRAY_T]);
        translate([0, 0.4, HANDLE_Z]) cbox([POST, D - 0.8, POST]);
    }
    if (DETAILED) {
        // Handle bar out past one end, on 45° brackets.
        for (y = [0.4, D - POST - 0.4]) hull() {
            translate([W - POST, y, HANDLE_Z - 3]) cube([POST, POST, 0.01]);
            translate([W + 2, y, HANDLE_Z - 0.01]) cube([0.01, POST, POST + 0.01]);
        }
        translate([W + 1.4, 0.4, HANDLE_Z]) cbox([POST, D - 0.8, POST]);
        // Wheels under the posts.
        for (x = [POST / 2, W - POST / 2], y = [0.4, D - POST - 0.4])
            wheel(x, y + (POST - WHEEL_T) / 2);
    } else {
        for (x = [0, W - POST]) translate([x, 0.4, 0])
            cbox([POST, D - 0.8, WHEEL_D * 0.6 + 0.5], bottom = false);
    }
    for (z = TRAY_Z) tray(z);
    if (DETAILED) {
        top = TRAY_Z[1] + TRAY_T - 0.01;
        low = TRAY_Z[0] + TRAY_T - 0.01;
        // Top tray: bottles, tumblers and an ice bucket.
        translate([6, 5, top]) bottle(3, 7, 11.5);
        translate([9.8, 8.5, top]) bottle(3.2, 6, 9.5, square = true);
        translate([13.6, 5, top]) bottle(3.4, 5.5, 9);
        for (p = [[18, 4.5], [21.2, 4.5], [18, 8], [21.2, 8]])
            translate([p[0], p[1], top]) tumbler();
        translate([25, 10.5, top]) difference() {
            cylinder(h = 4.4, r1 = 2.2, r2 = 2.6);
            translate([0, 0, 1]) cylinder(h = 4, r = 2.6 - mf(0.8));
        }
        // Lower tray: spare bottles.
        for (i = [0 : 3]) translate([6 + i * 3.6, 9, low])
            bottle(3, 7, [11.5, 10, 11.5, 9.5][i], square = i == 1);
        translate([22, 8, low]) tumbler(3.4, 4.5);
    }
}

figure() model();
