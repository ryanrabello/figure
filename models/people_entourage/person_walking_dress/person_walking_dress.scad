include <../../../lib/figure.scad>
include <../../../lib/people.scad>
// @name: Walking Person (Dress)
// @scales: 50 100

// Stylized, faceless adult walking in a long A-line dress (about 5'8"),
// facing -y. The dress is one flared solid instead of separate legs; the
// front foot pokes out under the hem and the arms swing slightly. The hem
// lifts off the base on a 45° chamfer, so nothing overhangs.

DRESS_WAIST = 40;
HEM_Z   = 4;          // hem height above the base
SWING   = 2.6;        // hand offset fore/aft of the body, in

// Horizontal ellipse slab (rx, ry half-widths) at height z, centre y.
module slab(rx, ry, z, y = 0, t = 0.2) {
    translate([0, y, z]) scale([rx, ry, 1]) cylinder(h = t, r = 1);
}

module dress(k = 1) {
    // A-line skirt from a fitted waist to a wide hem pushed forward by the
    // leading leg, then a 45° chamfer under the hem down to the base.
    hull() {
        slab(5.6 * k, 3.6 * k, DRESS_WAIST);
        slab(10.5 * k, 9 * k, HEM_Z, -1.8);
    }
    hull() {
        slab(10.5 * k, 9 * k, HEM_Z, -1.8);
        slab(10.5 * k - HEM_Z, 9 * k - HEM_Z, -0.5, -1.8);
    }
}

module feet() {
    // Front foot pokes out under the hem; the back one hides under it.
    for (s = [-1, 1])
        p_foot([s * 3.3, -s * 7.5, 3]);
}

module person_detailed() {
    dress();
    feet();
    p_chest([0, 0, DRESS_WAIST + 1], k = 0.95);
    sz = DRESS_WAIST + 13;                      // shoulder height
    for (s = [-1, 1]) {
        sh = [s * 8.0, 0, sz];
        hand = [s * 8.6, s * SWING, sz - 21.4];
        p_arm(sh, lerp(sh, hand, 0.5) + [0, s * 0.3, 0], hand, k = 0.95);
        p_tuck(hand, [s * 6.6, s * 1.2, sz - 25]);
    }
    p_head([0, 0, sz], [0, 0, sz + 10.2], r = 4.5);
}

module person_abstract() {
    dress();
    feet();
    hull() {
        translate([0, 0, DRESS_WAIST]) sphere(r = 5.5);
        translate([0, 0, DRESS_WAIST + 10]) sphere(r = 8);
    }
    translate([0, 0, DRESS_WAIST + 13]) cylinder(h = 8, r = max(2.3, mf(0) / 2));
    translate([0, 0, DRESS_WAIST + 23.5]) sphere(r = 5);
}

module model() {
    // Turned on the disc so the stride reads in the standard preview view.
    on_base(26) rotate(-50) translate([0, 1.2, 0])
        if (DETAILED) person_detailed(); else person_abstract();
}

figure() model();
