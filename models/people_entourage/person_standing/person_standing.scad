include <../../../lib/figure.scad>
// @name: Standing Person

// Stylized, faceless standing adult, about 5'9" (69 in) above the base disc.
// The person faces -y. Real-world inches; figure() scales to print size.

H      = 69;                      // standing height above the base, in
BASE_T = mf(0);                   // base disc thickness (0.8 mm printed)
BASE_D = max(22, mm2in(4));       // base disc diameter, in

// Rounded limb: hull of two spheres (a, b centres; ra, rb radii).
module seg(a, b, ra, rb) {
    hull() {
        translate(a) sphere(r = max(ra, mf(0) / 2));
        translate(b) sphere(r = max(rb, mf(0) / 2));
    }
}

module base() { ccyl(h = BASE_T, d = BASE_D, bottom = false); }

module person_detailed() {
    // Legs: joined at the hips, separated by a gap toward the ankles.
    for (s = [-1, 1]) {
        seg([s * 3.4, 0, 34], [s * 3.6, 0, 3], 3.2, 2.2);   // leg
        seg([s * 3.75, -0.9, 1.4], [s * 3.95, -4.6, 0.9], 1.93, 1.6); // foot
    }
    // Pelvis: tapers down into the legs so its underside stays under 45°.
    hull() {
        for (s = [-1, 1]) {
            translate([s * 4.2, 0, 37]) sphere(r = 4.0);
            translate([s * 3.4, 0, 29]) sphere(r = 3.2);
        }
    }
    // Chest: narrow waist widening to the shoulders.
    hull() {
        for (s = [-1, 1]) {
            translate([s * 3.9, 0, 41.5]) sphere(r = 3.9);
            translate([s * 6.0, 0, 54]) sphere(r = 3.4);
        }
    }
    // Arms: close to the body, overlapping the torso along their length.
    for (s = [-1, 1])
        seg([s * 8.4, 0, 54], [s * 8.9, -0.5, 32], 2.2, 1.8);
    // Neck and head (faceless sphere).
    translate([0, 0, 54]) cylinder(h = 8, r = 2.3);
    translate([0, 0, H - 4.6]) sphere(r = 4.6);
}

module person_abstract() {
    // Capsule body plus a head on a neck.
    hull() {
        cylinder(h = 1, r = 6.5);
        translate([0, 0, 50]) sphere(r = 8.5);
    }
    translate([0, 0, 54]) cylinder(h = 8, r = max(2.3, mf(0) / 2));
    translate([0, 0, H - 5]) sphere(r = 5);
}

module model() {
    base();
    // Clip anything that dips below the base top into the disc.
    intersection() {
        translate([0, 0, BASE_T]) {
            if (DETAILED) person_detailed(); else person_abstract();
        }
        translate([-50, -50, 0]) cube([100, 100, H + BASE_T + 1]);
    }
}

figure() model();
