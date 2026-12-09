include <../../../lib/figure.scad>
include <../../../lib/people.scad>
include <../../../lib/people_p1.scad>
// @name: Couple Holding Hands
// @scales: 50 100

// Two stylized, faceless adults holding hands side by side on one shared
// slot base, both facing -y: one 5'9" and one a little shorter (about
// 5'5", in a knee-length skirt). Their inner arms hang down and in to meet in a clasp between them.
// Printing: the clasp is the lowest point of the joined arms, so a short
// tuck at about 48° runs from it down into the taller person's thigh;
// both arms then grow upward from the clasp.

XA = -12.5;           // taller person's centre
XB = 12.5;            // shorter person's centre
KB = 0.94;           // shorter person's scale

SH_A  = [XA, 0, 0] + shoulder_pt(1);
SH_B  = [XB, 0, 0] + shoulder_pt(-1) * KB;
CLASP = [0, -1.6, 31.6];

module inner_arm(sh, k, detailed) {
    if (detailed) p_arm(sh, lerp(sh, CLASP, 0.5) + [0, -0.4, 0], CLASP, k);
    else seg(sh, CLASP, 2.2, 1.8);
}

module people(detailed) {
    if (detailed) {
        translate([XA, 0, 0]) standing_body(arms = [true, false]);
        translate([XB, 0, 0]) standing_body(KB, 4.45, arms = [false, true]);
        translate([XB, 0, 0]) skirt();
    } else {
        translate([XA, 0, 0]) adult_abstract();
        translate([XB, 0, 0]) adult_abstract(ADULT_H * KB, KB);
        translate([XB, 0, 0]) skirt();
    }
    inner_arm(SH_A, 1, detailed);
    inner_arm(SH_B, KB, detailed);
    translate(CLASP) sphere(r = 2.1);
    // Tuck from the clasp down into the taller person's thigh.
    p_tuck(CLASP, [-6.3, -0.6, 24.5]);
}

// Knee-length A-line skirt for the shorter person (centred on her), with a
// 45° chamfer under the hem back into the legs.
module slab(rx, ry, z, t = 0.2) { translate([0, 0, z]) scale([rx, ry, 1]) cylinder(h = t, r = 1); }
module skirt() {
    k = KB;
    hull() { slab(7.6 * k, 4.3 * k, 37 * k); slab(9.6 * k, 6.0 * k, 19 * k); }
    hull() { slab(9.6 * k, 6.0 * k, 19 * k); slab(9.6 * k - 4, 6.0 * k - 4, 19 * k - 4); }
}

// Shared base: two discs joined into a rounded slot under both people.
module shared_base() {
    hull() {
        translate([XA, 0, 0]) ccyl(h = BASE_T, d = 20, bottom = false);
        translate([XB, 0, 0]) ccyl(h = BASE_T, d = 19, bottom = false);
    }
}

module model() {
    shared_base();
    intersection() {
        translate([0, 0, BASE_T]) people(DETAILED);
        translate([-100, -100, 0]) cube([200, 200, 200]);
    }
}

figure() model();
