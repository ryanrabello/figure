include <../../../lib/figure.scad>
// @name: Exercise Bike
// @scales: 50 100

// Upright exercise bike, about 40 x 22 x 47 in, front (flywheel) at x = 0.
// Stabilizer feet and a centre beam form the base. The flywheel housing is
// a disc whose lower sides drop straight to the base below its 45° tangent
// points. The frame tube climbs to the seat post at exactly 45°, the
// saddle and console flare out at 45°, and the handlebars are a V of two
// 45° bars, so nothing overhangs.
T = max(2.5, mf(1));          // tube section
R = 10;  FX = 13;  FZ = 12.5; // flywheel housing radius and centre
HT = 6;                       // housing thickness
PX = 31;                      // seat post x
SZ = 35;                      // saddle bottom
SX = 9;                       // stem x at the bottom

module seg(a, b, t = T) hull() {
    translate(a - [t / 2, t / 2, t / 2]) cbox([t, t, t], c = 0.4);
    translate(b - [t / 2, t / 2, t / 2]) cbox([t, t, t], c = 0.4);
}

// Disc with axis along y, thickness t, its lower 90° filled straight down
// to z = z0 so every underside is 45° or steeper.
module ydisc(c, r, t, z0) {
    k = r * sqrt(0.5);
    hull() {
        translate([c[0], c[1] + t / 2, c[2]]) rotate([90, 0, 0]) ccyl(h = t, r = r, c = 0.5);
        translate([c[0] - k, c[1] - t / 2 + 0.5, z0]) cube([2 * k, t - 1, c[2] - k - z0]);
    }
}

module model() {
    // base: front and rear stabilizers + centre beam
    translate([FX - 4, -11, 0]) cbox([6, 22, 2.5], c = 0.6, bottom = false);
    translate([PX - 2, -10, 0]) cbox([6, 20, 2.5], c = 0.6, bottom = false);
    translate([FX - 4, -T / 2, 0]) cbox([PX - FX + 8, T, 2.5], c = 0.4, bottom = false);
    if (DETAILED) for (x = [FX - 4, PX - 2], y = [-11.5, 9.5])
        translate([x + 0.5, y + (y < 0 ? 0.5 : 0), 0]) cbox([5, 1.5, 1.2], c = 0.3, bottom = false);   // levelling feet

    // flywheel housing
    difference() {
        ydisc([FX, 0, FZ], R, HT, 0);
        if (DETAILED) for (s = [-1, 1]) translate([FX, s * (HT / 2 + 0.01), FZ])
            rotate([s * 90, 0, 0]) difference() { cylinder(h = 0.6, r = R - 1.5, center = true); cylinder(h = 2, r = R - 1.5 - mg(0.6), center = true); }
    }
    // frame tube at 45° from the housing to the seat post
    seg([FX + 6, 0, FZ + 3], [PX, 0, FZ + 3 + PX - FX - 6]);
    // seat post and saddle (45° flare)
    seg([PX, 0, T / 2], [PX + 1, 0, SZ - 4]);
    hull() {
        translate([PX + 1 - T / 2, -T / 2, SZ - 7]) cbox([T, T, 1], c = 0.3);
        translate([PX - 3, -3.25, SZ]) cbox([10, 6.5, 2.5], c = 0.8, bottom = false);
        translate([PX - 5.5, -1.5, SZ + 0.5]) cbox([4, 3, 2], c = 0.5);
    }
    // handlebar stem from the housing, leaning back a little
    seg([SX, 0, FZ + 6], [SX + 3, 0, 40]);
    // console: 45° flare on the stem top
    hull() {
        translate([SX + 3 - T / 2, -T / 2, 37]) cbox([T, T, 1], c = 0.3);
        translate([SX - 0.5, -4, 41]) cbox([6, 8, 3], c = 0.6, bottom = false);
    }
    // handlebars: two 45° bars rising outward, with grips
    for (s = [-1, 1]) {
        seg([SX + 3, 0, 38], [SX + 3, s * 9, 47]);
        if (DETAILED) seg([SX + 3, s * 9, 47], [SX + 3, s * 10, 48], t = T + 0.6);
    }
    if (DETAILED) for (s = [-1, 1]) {
        // crank hub and one crank arm rising at 45° to a pedal
        hx = PX - 9;  hz = 12;
        ydisc([hx, s * (T / 2 + 1), hz], 2.6, 2, 0);
        a = s < 0 ? [hx - 5, s * (T / 2 + 2.2), hz + 5] : [hx + 5, s * (T / 2 + 2.2), hz + 5];
        seg([hx, s * (T / 2 + 2.2), hz], a, t = mf(1.4));
        hull() {
            translate(a + [-2, s > 0 ? 0 : -3.5, -1]) cbox([4, 3.5, 1.6], c = 0.3);
            translate(a + [-0.5, s > 0 ? 0 : -3.5, -3.5]) cube([1, 3.5, 0.5]);
        }
    }
}

figure() model();
