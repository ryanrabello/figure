include <../../../lib/figure.scad>
// @name: Vase (Tall)
// @scales: 50

// Tall slim vase, 10 tall, about 4.4 across: a solid revolved profile with a
// flat base, a shallow dimple at the mouth and no hollow. The profile never
// widens faster than it rises (<= 45° overhang). Real-world inches.

H = 10;
// Key points [radius, z] of the outer profile, bottom to top. Between them
// the radius eases smoothly (cosine), so the steepest flare is near the
// midpoint of a segment at pi/2 * dr/dz: keep that <= 1.
KEYS = [
    [1.65, 0.0],     // foot, base chamfer starts
    [1.85, 0.2],     // 45° base chamfer
    [2.20, 3.2],     // belly
    [0.95, 7.8],     // neck
    [1.35, H],       // flared lip
];
LIP_IN = 0.75;       // flat rim ring inside the lip
DIMPLE = 0.5;        // mouth dimple depth
N = 12;              // samples per segment

function ease(t) = (1 - cos(180 * t)) / 2;
function seg(a, b) = [for (j = [0 : N - 1]) let(t = j / N)
    [a[0] + (b[0] - a[0]) * ease(t), a[1] + (b[1] - a[1]) * t]];
PROFILE = concat(
    [[0, 0]],
    [KEYS[0], KEYS[1]],                                   // straight chamfer
    [for (i = [1 : len(KEYS) - 2]) each seg(KEYS[i], KEYS[i + 1])],
    [KEYS[len(KEYS) - 1],
     [KEYS[len(KEYS) - 1][0] - LIP_IN, H],                // rim ring
     [0, H - DIMPLE]]);                                   // mouth dimple

module model() {
    rotate_extrude($fn = 64) polygon(PROFILE);
}

figure() model();
