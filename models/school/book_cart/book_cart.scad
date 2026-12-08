include <../../../lib/figure.scad>
// @name: Library Book Cart

// Double-sided library book cart, 36 x 16 x 40 in, on a solid base that
// hides the casters. Three levels of shelves on each side slope down toward
// a centre spine so the books lean back; a handle slot in each end panel.
// Length along x. At 1:50 some shelves hold rows of books.
// Printed standing on its end (the x = 0 end panel on the bed): the
// shelves, spine and base become vertical walls. Previews render it upright.
// At 1:100 / 1:200 it is a solid block with an A-shaped top, printed upright.
L = 36;  W = 16;  H = 40;
ET = mf(1);               // end panel thickness
SP = mf(1);               // spine thickness
ST = mf(1);               // shelf thickness
BASE = 5;                 // solid base (casters hidden)
SLOPE = 15;               // shelf slope toward the spine, degrees
LEVELS = [BASE + 1, 17, 28];   // shelf top at the spine
LIP = 2;                  // lip at the shelf's outer edge

module on_end() {
    if (PREVIEW || !DETAILED) children();
    else translate([H, 0, 0]) rotate([0, -90, 0]) children();
}

// Chamfered plate in the y-z plane, length t along x (convex shapes).
module cplate(t, k = 0.3) {
    hull() {
        translate([k, 0, 0]) rotate([90, 0, 90]) linear_extrude(t - 2 * k) children();
        rotate([90, 0, 90]) linear_extrude(t) offset(delta = -k) children();
    }
}

// Shelf on side s (+1: y > W/2) with its top at the spine at height z.
module shelf(s, z) {
    run = W / 2 - 0.3;
    rise = run * tan(SLOPE);
    yc = W / 2;  yo = W / 2 + s * run;
    translate([ET - 0.3, 0, 0]) cplate(L - 2 * ET + 0.6) polygon(s > 0
        ? [[yc, z - ST], [yo, z + rise - ST], [yo, z + rise], [yc, z]]
        : [[yo, z + rise - ST], [yc, z - ST], [yc, z], [yo, z + rise]]);
    // lip
    translate([ET - 0.3, s > 0 ? yo - mf(0.8) : yo, z + rise - ST])
        cbox([L - 2 * ET + 0.6, mf(0.8), ST + LIP]);
}

// Row of books on side s at level z: decreasing heights along +x, so they
// only ever step down when printed on end.
module books(s, z, n, x0 = ET - 0.37) {
    t = 1.6;
    translate([x0, W / 2, z]) rotate([s * SLOPE, 0, 0])
        for (i = [0 : n - 1]) {
            h = 9.5 - i * 2.4 / n;
            translate([i * t, s > 0 ? SP / 2 - 0.3 : -SP / 2 + 0.3 - 7, -0.3])
                cbox([t + 0.01, 7, h], c = 0.3, bottom = false);
        }
}

module detailed() {
    // Solid base with caster notches (45° roofs).
    difference() {
        translate([0, 0.5, 0]) cbox([L, W - 1, BASE + 0.5], bottom = false);
        for (x = [1.5, L - 5.5]) for (y = [-1, W - 2])
            translate([x, y, -0.01]) rotate([90, 0, 90]) linear_extrude(4)
                polygon([[0, 0], [3, 0], [3, 1.5], [1.5, 3], [0, 1.5]]);
    }
    // End panels with a handle slot near the top.
    for (x = [0, L - ET]) difference() {
        translate([x, 0, 0]) cbox([ET, W, H]);
        translate([x - 1, W / 2 - 4, H - 4.5]) cube([ET + 2, 8, 2]);
    }
    // Spine.
    translate([ET - 0.3, W / 2 - SP / 2, BASE]) cbox([L - 2 * ET + 0.6, SP, H - BASE - 1]);
    // Shelves.
    for (s = [-1, 1], z = LEVELS) shelf(s, z);
    // Books.
    books(1, LEVELS[0], 12);
    books(-1, LEVELS[1], 15);
    books(1, LEVELS[2], 9);
    books(-1, LEVELS[2], 18);
}

module abstract() {
    hull() {
        translate([0, 0.5, 0]) cbox([L, W - 1, BASE]);
        translate([0, 0, BASE - 0.5]) cbox([L, W, H - BASE - 6]);
        translate([0, W / 2 - 2, BASE]) cbox([L, 4, H - BASE]);
    }
    for (x = [0, L - mf(1)]) translate([x, 0, 0]) cbox([mf(1), W, H]);
}

module model() on_end() { if (DETAILED) detailed(); else abstract(); }

figure() model();
