include <../../../lib/figure.scad>
// @name: Large Planter

// Large outdoor planter box with a stylized plant, 30 in wide and about
// 48 in tall overall. Real-world inches. The box flares slightly toward the
// top (5°), the soil sits 2 in below the rim, and the plant is a fan of
// tapered blades that lean out no more than 35° from vertical (at 1:50) or a
// faceted bush with a 45° underside (at 1:100 / 1:200).

W    = 30;     // box width at the rim
WB   = 26;     // box width at the foot
BH   = 24;     // box height
SOIL = BH - 2; // soil level
PH   = 48;     // overall height

module box() {
    difference() {
        hull() {
            translate([-WB / 2, -WB / 2, 0]) cbox([WB, WB, 1], bottom = false);
            translate([-W / 2, -W / 2, BH - 3]) cbox([W, W, 3], c = 1);
        }
        // soil recess (vertical walls)
        translate([-W / 2 + 2, -W / 2 + 2, SOIL]) cube([W - 4, W - 4, 10]);
    }
    if (DETAILED)   // a foot band: slightly proud plinth with a 45° top
        hull() {
            translate([-WB / 2 - 0.6, -WB / 2 - 0.6, 0]) cube([WB + 1.2, WB + 1.2, 2]);
            translate([-WB / 2, -WB / 2, 0]) cube([WB, WB, 2.6]);
        }
}

// Blade from the soil at radius r0, angle a, leaning out by angle lean,
// reaching height h above the soil.
module blade(a, r0, lean, h, w = 4.2) {
    t = mf(1.2);
    tip = mf(1);
    dx = h * tan(lean);
    rotate(a) hull() {
        translate([r0, -w / 2, SOIL - 1]) cube([t, w, 1]);
        translate([r0 + dx, -tip / 2, SOIL + h - tip]) cube([tip, tip, tip]);
    }
}

module plant_detailed() {
    h = PH - SOIL;
    for (i = [0 : 11]) blade(i * 30, 3, 33, h * (0.62 + 0.12 * (i % 3)));
    for (i = [0 : 6]) blade(i * 360 / 7 + 15, 1, 18, h * (0.85 + 0.15 * (i % 2)));
    translate([0, 0, SOIL - 1]) cylinder(h = 4, r1 = 7, r2 = 5);   // crown
}

module blob(p, r, fn) {
    rb = max(r * sqrt(2) * 1.04 - p[2], r * 0.25);
    hull() {
        translate(p) sphere(r = r, $fn = fn);
        translate([p[0], p[1], 0]) cylinder(h = 0.01, r = rb, $fn = fn);
    }
}

module plant_abstract() {
    // bush resting on the soil; blobs are built in soil-local coordinates
    translate([0, 0, SOIL - 0.5]) intersection() {
        union() {
            blob([0, 0, 13], 13.5, 8);
            for (i = [0 : 3]) blob([7 * cos(i * 90), 7 * sin(i * 90), 9], 8, 8);
        }
        translate([-50, -50, 0]) cube([100, 100, 100]);
    }
}

module model() {
    box();
    if (DETAILED) plant_detailed(); else plant_abstract();
}

figure() model();
