include <../../../lib/figure.scad>
// @name: Potted Plant (Small)
// @scales: 50

// Small potted plant, about 10 tall and 8.5 across: a tapered pot with a
// rolled rim holding a rosette of broad pointed leaves. Each leaf is a flat
// blade: two balls side by side at its base hulled to a smaller ball at the
// tip, so its underside leans out at most 38° + 5° taper from vertical
// (under 45°). The blade is 0.8 mm thick printed and tapers to a point. Leaf bases sit below the soil, so their round
// undersides are buried in the pot. Real-world inches.

POT_H   = 4.5;
POT_RB  = 1.9;                // pot radius at the base
POT_RT  = 2.4;                // pot radius under the rim
RIM_R   = 2.7;
RIM_H   = 0.9;
SOIL    = 0.4;                // soil sits this far below the rim

// Leaf rings: [count, tilt from vertical, length, phase, base half-width].
LEAF_T   = mf(0) / 2;         // blade half-thickness: 0.8 mm thick printed
LEAF_TIP = 0.4;               // tip ball radius (the point of the leaf)
RINGS = [
    [3, 10, 6.2,  0, 1.0],    // inner, near vertical
    [4, 24, 5.8, 45, 1.2],    // middle
    [5, 38, 5.0, 10, 1.3],    // outer, spreading over the rim
];
LEAF_R0 = 0.6;                // leaf bases sit on this circle

module pot() {
    rotate_extrude($fn = 64) polygon([
        [0, 0], [POT_RB - 0.25, 0], [POT_RB, 0.25],             // 45° foot chamfer
        [POT_RT, POT_H - RIM_H],                                // tapered wall
        [RIM_R, POT_H - RIM_H + (RIM_R - POT_RT) * 1.2],        // rim flare < 45°
        [RIM_R, POT_H - 0.2], [RIM_R - 0.2, POT_H],             // soft top edge
        [RIM_R - 0.6, POT_H], [RIM_R - 0.6 - SOIL, POT_H - SOIL],
        [0, POT_H - SOIL]]);
}

// Blade in the y-z plane, leaning toward +x. Base balls sit LEAF_T below
// the soil so only their top halves show.
module leaf(tilt, len, hw) {
    assert(tilt + atan((LEAF_T - LEAF_TIP) / len) <= 44, "leaf too flat");
    translate([0, 0, -LEAF_T]) hull() {
        for (y = [-hw, hw]) translate([0, y, 0]) sphere(r = LEAF_T, $fn = 16);
        rotate([0, tilt, 0]) translate([0, 0, len]) sphere(r = LEAF_TIP, $fn = 12);
    }
}

module model() {
    pot();
    for (g = RINGS, i = [0 : g[0] - 1])
        rotate(g[3] + i * 360 / g[0])
            translate([LEAF_R0, 0, POT_H - SOIL]) leaf(g[1], g[2], g[4]);
}

echo(str("plant_small: top at ", max([for (g = RINGS) POT_H - SOIL + g[2] * cos(g[1])]), " in"));
figure() model();
