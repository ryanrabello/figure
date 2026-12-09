include <../../../lib/figure.scad>
// @name: Bench Press Rack

// Olympic flat bench with fixed uprights, about 48 x 76 x 49 in, bench
// along x with its head at x = 0 and the barbell racked across y. One
// solid: the bar's shaft bridges between the cradles on top of the two
// uprights, and the plates hang flat against the uprights' outer faces.
// Each plate is a "teardrop": below its 45° tangent points the rim runs
// straight to a tip, so the plate never overhangs more than 45°; the tip
// line sits on a small 45° web from the upright.
BL = 48;  BW = 12;  BH = 17;        // bench pad
UX = 6;  US = 3;                    // upright centre x and section
UO = 25.75;                         // upright outer face (|y|): inner collar
BZ = 40;                            // bar centre height
BD = max(1.6, mf(1));               // bar shaft diameter
SD = max(2, mf(1));                 // sleeve diameter
PR = 8.85;  PT = 2.2;  NP = 2;      // 45 lb plates
SLEEVE = NP * PT + 1.2 + 2;         // plates + collar + bare end

// octagonal rod along y with a flat bottom (bridges cleanly)
module ybar(y0, y1, d) translate([UX, y0, BZ]) rotate([-90, 0, 0]) rotate(22.5)
    cylinder(h = y1 - y0, d = d / cos(22.5), $fn = 8);

// plate in the x-z plane, inner face at y = 0, growing to +y
module plate(r, t, face) {
    k = 0.4;  f = face && DETAILED;
    rotate([-90, 0, 0]) difference() {
        union() {
            if (f) ccyl(h = t, r = r, c = k);
            hull() {
                if (f) translate([0, 0, 0.7]) ccyl(h = t - 0.7, r = r, c = k, bottom = false);
                else ccyl(h = t, r = r, c = k);
                z0 = f ? 0.7 : k;
                translate([-0.1, r * sqrt(2) + 0.3, z0]) cube([0.2, 0.2, t - k - z0]);
            }
        }
        if (f) translate([0, 0, -0.65]) difference() {
            cylinder(h = 1, r = r - 1.2);
            cylinder(h = 3, r = r * 0.35, center = true);
        }
    }
}

module plates() {
    ts = DETAILED ? NP * PT : max(NP * PT, mf(1));
    // plates on the +y sleeve; outer plate first (index 0 = outermost)
    if (DETAILED) for (i = [0 : NP - 1]) translate([UX, UO + (NP - i) * PT, BZ]) mirror([0, 1, 0]) plate(PR, PT + 0.05, i == 0);
    else translate([UX, UO + ts, BZ]) mirror([0, 1, 0]) plate(PR, ts + 0.05, true);
    // collar
    translate([UX, UO + ts - 0.05, BZ]) rotate([-90, 0, 0]) rotate(22.5) cylinder(h = 1.25, d = 3.2 / cos(22.5), $fn = 8);
    ybar(UO, UO + ts + 1.2 + 2, SD);
    // 45° web under the stack's tip line
    zt = BZ - PR * sqrt(2) - 0.3;
    hull() {
        translate([UX - 0.8, UO - 0.1, zt]) cube([mf(1.6), ts + 0.1, 0.1]);
        translate([UX - 0.8, UO - 0.1, zt - ts]) cube([mf(1.6), 0.4, 0.1]);
    }
}

module bench() {
    tw = 3;  inset = (BW - tw) / 2;  zt = BH - 2 - inset - 1;
    // seat and back pads on 45° tapers
    for (p = [[0, 32], [32 + mg(0.8), BL - 32 - mg(0.8)]]) hull() {
        translate([p[0], -BW / 2, BH - 2]) cbox([p[1], BW, 2], c = 0.6, bottom = false);
        translate([p[0] + inset, -tw / 2, zt]) cbox([p[1] - 2 * inset, tw, 1], c = 0.4);
    }
    sp = max(3, mf(1));
    difference() {
        translate([3, -sp / 2, 0]) cbox([BL - 6, sp, zt + 0.5], c = 0.4, bottom = false);
        if (DETAILED) for (a = [12, 26]) translate([0, sp, 0]) rotate([90, 0, 0])
            linear_extrude(sp * 2) polygon([[a, 3.5], [a + 10, 3.5], [a + 5, 8.5]]);
    }
    translate([BL - 4, -9, 0]) cbox([4, 18, 3], c = 0.6, bottom = false);
}

module model() {
    bench();
    us = max(US, mf(1));
    // floor frame: crossbar under the bench head and a foot under each upright
    translate([UX - us / 2, -UO, 0]) cbox([us, 2 * UO, 3], c = 0.5, bottom = false);
    for (s = [-1, 1]) translate([UX - 12, s > 0 ? UO - us : -UO, 0]) cbox([24, us, 3], c = 0.5, bottom = false);
    for (s = [-1, 1]) {
        y0 = s > 0 ? UO - us : -UO;
        // upright up to the bar, with a cradle (two lips) on top
        translate([UX - us / 2, y0, 0]) cbox([us, us, BZ - BD / 2 + 0.2], c = 0.5, bottom = false);
        for (dx = [-1, 1]) translate([UX + dx * (BD / 2 + 0.6) - 0.6 - (dx < 0 ? 0 : -0.0), y0, BZ - BD / 2 - 0.5])
            cbox([mf(1.2), us, BD + 1.5], c = 0.3);
        if (DETAILED) for (z = [20 : 3 : 34]) translate([UX - us / 2 - 0.3, y0 + us / 2 - 0.5, z]) cube([0.6, 1, 1.4]);   // adjustment holes (front)
        mirror([0, s < 0 ? 1 : 0, 0]) plates();
    }
    // bar shaft bridging between the cradles (knurl rings at 1:50)
    ybar(-UO, UO, BD);
}

figure() model();
