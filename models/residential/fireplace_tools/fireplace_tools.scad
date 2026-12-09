include <../../../lib/figure.scad>
// @name: Fireplace Tool Set
// @scales: 50

// Fireplace tool stand, about 12 dia x 31 tall: a round base with a centre
// post and three tools standing round it (poker, brush, shovel), each
// joined to the post near the top by a 45° strut. Every rod is at least
// mf() thick. Real-world inches.
BASE_D = 12;  BASE_T = mf(1.2);
POST_D = mf(2.0);  POST_H = 28;
ROD = mf(1.6);                    // tool shaft
R = 3.8;                          // tool radius from the post
TOOL_H = 29;                      // tool top (handle)
STRUT_Z = 24;                     // strut start on the post

// 45° strut from the post (at z) out to radius r (ends r higher).
module strut(a, z, r)
    rotate(a) hull() {
        translate([0, 0, z]) cylinder(h = ROD, d = ROD);
        translate([r, 0, z + r + 0.013]) rotate(7) cylinder(h = ROD, d = ROD);
    }

// Knob handle: 45° cone up to a chamfered disc.
module knob(h)
    translate([0, 0, h]) {
        cylinder(h = 0.61, r1 = ROD / 2, r2 = ROD / 2 + 0.6);
        translate([0, 0, 0.6]) ccyl(1.4, d = ROD + 1.2, bottom = false);
    }

module poker() {
    cylinder(h = TOOL_H, d = ROD);
    // Hook: a 45° spur near the tip, leaning up and out.
    hull() {
        translate([0, 0, 3]) cylinder(h = ROD, d = ROD);
        translate([2.2, 0, 5.2]) cylinder(h = ROD, d = ROD);
    }
    knob(TOOL_H);
}

module brush() {
    cylinder(h = TOOL_H, d = ROD);
    // Bristle head: a block flaring up at 45° into a collar.
    translate([-1.7, -1.3, 0]) cbox([3.4, 2.6, 4.5], bottom = false);
    translate([0, 0, 4.49]) cylinder(h = 1.2, r1 = 1.5, r2 = ROD / 2);
    knob(TOOL_H);
}

module shovel() {
    cylinder(h = TOOL_H, d = ROD);
    // Blade: a flat scoop with raised sides, tapering at 45° into the shaft.
    translate([-2.2, -mf(1.6) / 2, 0]) cbox([4.4, mf(1.6), 5.5], bottom = false);
    hull() {
        translate([-2.2, -mf(1.6) / 2, 5.49]) cube([4.4, mf(1.6), 0.01]);
        translate([-ROD / 2, -mf(1.6) / 2, 7.2]) cube([ROD, mf(1.6), 0.01]);
    }
    knob(TOOL_H);
}

module model() {
    ccyl(BASE_T, d = BASE_D, bottom = false);
    // Centre post with a finial.
    cylinder(h = POST_H, d = POST_D);
    translate([0, 0, POST_H]) {
        cylinder(h = 0.81, r1 = POST_D / 2, r2 = POST_D / 2 + 0.8);
        translate([0, 0, 0.8]) ccyl(1.6, d = POST_D + 1.6, bottom = false);
    }
    angs = [90, 210, 330];
    for (i = [0 : 2]) let(a = angs[i]) {
        // Tool standing on the base, turned to face outward.
        rotate(a) translate([R, 0, BASE_T - 0.01]) rotate(90) {
            if (i == 0) poker();
            if (i == 1) brush();
            if (i == 2) shovel();
        }
        strut(a, STRUT_Z, R);
    }
}

figure() model();
