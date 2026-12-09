include <../../../lib/figure.scad>
// @name: Rowing Machine

// Air rowing machine, about 96 x 24 x 38 in, flywheel at x = 0. The
// monorail rides on a solid keel panel with 45° truss windows, the seat
// straddles the rail on 45° flanks, and the foot plates lean at 45° on
// small webs. The fan housing drops straight to the floor below its 45°
// tangent points; the monitor arm climbs back at 45°.
L = 96;
RW = 4;  RZ = 12;             // rail width, rail top
K = max(2, mf(1));            // keel thickness
R = 11;  FX = 10;  FZ = 13;   // flywheel housing
HT = 10;
T = max(2, mf(1));
SX = 54;                      // seat x

module seg(a, b, t = T) hull() {
    translate(a - [t / 2, t / 2, t / 2]) cbox([t, t, t], c = 0.4);
    translate(b - [t / 2, t / 2, t / 2]) cbox([t, t, t], c = 0.4);
}

module ydisc(c, r, t, z0) {
    k = r * sqrt(0.5);
    hull() {
        translate([c[0], c[1] + t / 2, c[2]]) rotate([90, 0, 0]) ccyl(h = t, r = r, c = 0.6);
        translate([c[0] - k, c[1] - t / 2 + 0.5, z0]) cube([2 * k, t - 1, c[2] - k - z0]);
    }
}

module model() {
    // front stabilizer and rear foot
    translate([FX - 5, -12, 0]) cbox([10, 24, 2.5], c = 0.6, bottom = false);
    translate([L - 8, -10, 0]) cbox([7, 20, 2.5], c = 0.6, bottom = false);
    translate([L - 8, -RW / 2, 0]) cbox([7, RW, RZ - 1], c = 0.4, bottom = false);
    // keel panel (with 45° truss windows) and the monorail on a 45° taper
    difference() {
        translate([FX, -K / 2, 0]) cbox([L - FX - 2, K, RZ - 2], c = 0.4, bottom = false);
        if (DETAILED) for (a = [24 : 14 : L - 20]) translate([0, K, 0]) rotate([90, 0, 0])
            linear_extrude(K * 2) polygon([[a, 2], [a + 12, 2], [a + 6, 8]]);
    }
    hull() {
        translate([FX + 8, -RW / 2, RZ - 3]) cbox([L - FX - 9, RW, 3], c = 0.5, bottom = false);
        translate([FX + 8, -K / 2, RZ - 3 - (RW - K) / 2 - 0.5]) cube([L - FX - 9, K, 0.5]);
    }
    // flywheel / fan housing
    difference() {
        ydisc([FX, 0, FZ], R, HT, 0);
        if (DETAILED) for (s = [-1, 1]) translate([FX, s * HT / 2, FZ]) rotate([90, 0, 0]) {
            // vent ring and hub on each face
            difference() { cylinder(h = 1.2, r = R - 2, center = true); cylinder(h = 3, r = R - 2 - mg(0.8), center = true); }
            for (a = [0 : 45 : 135]) rotate(a) cube([2 * (R - 3), mg(0.6), 1.2], center = true);
        }
    }
    // seat straddling the rail
    hull() {
        translate([SX, -5.5, RZ + 2]) cbox([12, 11, 2.5], c = 0.8, bottom = false);
        translate([SX + 1, -RW / 2 + 0.2, RZ - 2.5]) cube([10, RW - 0.4, 0.5]);
    }
    // foot plates: 45° slabs facing the seat, on 45° webs from the rail
    for (s = [-1, 1]) {
        y0 = s > 0 ? RW / 2 - 0.5 : -RW / 2 - 7.5;
        translate([0, y0, 0]) hull() {
            translate([30, 0, RZ - 2]) cube([mf(1.6), 8, 0.1]);
            translate([30 - 8, 0, RZ + 6]) cube([mf(1.6), 8, 0.1]);
        }
        // web under the plate's lower edge
        hull() {
            translate([30, y0 + (s > 0 ? 0 : 8 - 0.5), RZ - 2]) cube([mf(1.6), 0.5, 0.1]);
            translate([30, s > 0 ? RW / 2 - 0.5 : -RW / 2, RZ - 2 - 8.5]) cube([mf(1.6), 0.5, 0.1]);
            translate([30, y0 + (s > 0 ? 8 - 0.5 : 0), RZ - 2]) cube([mf(1.6), 0.5, 0.1]);
        }
        // heel cup lip
        if (DETAILED) translate([30, y0, RZ - 2]) cbox([mf(1.6), 8, 2], c = 0.3);
        // handle grip rising at 45° from the housing front
        if (DETAILED) seg([FX + R - 1, s * (HT / 2 - 1), FZ + 6], [FX + R - 1, s * 10, FZ + 12.5], t = mf(1.4));
    }
    // monitor arm climbing at 45° toward the seat, monitor flared at 45°
    seg([FX + 3, 0, FZ + R - 2], [FX + 15, 0, FZ + R + 10]);
    hull() {
        translate([FX + 15 - T / 2, -T / 2, FZ + R + 6.5]) cbox([T, T, 1], c = 0.3);
        translate([FX + 13.5, -4, FZ + R + 11]) cbox([3, 8, 6], c = 0.5, bottom = false);
    }
}

figure() model();
