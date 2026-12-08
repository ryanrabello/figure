include <../../../lib/figure.scad>
// @name: Shrub

// Low rounded shrub, about 48 in wide and 36 in tall. Real-world inches.
// A cluster of faceted (low-poly) blobs. Each blob is a sphere hulled to a
// disc on the ground, sized so the hull's sides are tangent at 45° or
// steeper: the whole underside tapers in at 45° to a flat base.

// Blob: sphere of radius r centred at [x, y, z]; its 45° skirt meets the
// ground in a disc of radius r*sqrt(2) - z (or wider, which is steeper).
module blob(p, r, fn) {
    rb = max(r * sqrt(2) * 1.04 - p[2], r * 0.25);
    hull() {
        translate(p) rotate([0, 0, p[0] * 7 + p[1] * 3]) sphere(r = r, $fn = fn);
        translate([p[0], p[1], 0]) cylinder(h = 0.01, r = rb, $fn = fn);
    }
}

// [x, y, z, r]
BLOBS_D = concat(
    [[0, 0, 18, 18]],
    [for (i = [0 : 6]) let(a = i * 360 / 7 + 10, rr = 12 + (i % 2) * 1.5)
        [rr * cos(a), rr * sin(a), 12 + (i % 3) * 2, 11 + (i % 3)]],
    [for (i = [0 : 2]) let(a = i * 120 + 40)
        [8 * cos(a), 8 * sin(a), 22, 11]]);
BLOBS_A = concat(
    [[0, 0, 18, 18]],
    [for (i = [0 : 3]) let(a = i * 90 + 45) [13 * cos(a), 13 * sin(a), 13, 12]]);

module model() {
    blobs = DETAILED ? BLOBS_D : BLOBS_A;
    intersection() {
        union() for (b = blobs) blob([b[0], b[1], b[2]], b[3], DETAILED ? 9 : 8);
        translate([-100, -100, 0]) cube([200, 200, 100]);
    }
}

figure() model();
