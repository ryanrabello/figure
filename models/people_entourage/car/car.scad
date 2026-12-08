include <../../../lib/figure.scad>
// @name: Car (Sedan)

// Generic mid-size sedan, about 190 x 72 x 57 in. Real-world inches.
// Length along x (front at +x), width along y.

L  = 190;    // overall length
W  = 72;     // overall width
H  = 57;     // overall height
BELT = 38;   // beltline: top of the lower body
CLR  = 10;   // body underside at the sides (ground clearance look)

WR  = 13;    // wheel radius (26 in tire)
WW  = 8;     // tire width
WB  = 112;   // wheelbase
WX  = [-WB / 2 + 4, WB / 2 + 4];   // wheel centres along x
GAP = mg(1.5);                      // wheel-well clearance around the tire

// Lower body: full-length box with lower, chamfered hood/trunk ends, hulled
// down at 45° to an inset flat underbody so nothing overhangs.
module lower_body() {
    hull() {
        translate([-L / 2, -W / 2, CLR]) cbox([L, W, 22], c = 6);
        translate([-L / 2 + 22, -W / 2, CLR]) cbox([L - 44, W, BELT - CLR], c = 5);
        translate([-L / 2 + CLR, -W / 2 + CLR, 0])
            cube([L - 2 * CLR, W - 2 * CLR, 0.01]);
    }
}

// Greenhouse (cabin): tapered hull from the beltline to the roof.
// lo/hi: [x0, x1, half-width] at the beltline / roof; d insets all faces.
GH_LO = [-58, 42, W / 2 - 3];
GH_HI = [-40, 18, W / 2 - 9];
module gh(lo = GH_LO, hi = GH_HI, d = 0, z0 = BELT - 6) {
    hull() {
        translate([lo[0] + d, -lo[2] + d, z0])
            cube([lo[1] - lo[0] - 2 * d, 2 * (lo[2] - d), 0.01]);
        translate([hi[0] + d, -hi[2] + d, H - 3 - d])
            cbox([hi[1] - hi[0] - 2 * d, 2 * (hi[2] - d), 3], c = 2);
    }
}

// Shallow window recesses (detailed only): side windows with a B-pillar,
// plus windshield and rear window. zt lowers the top of the zone.
module window_zones(zt = H - 4) {
    m = 6;   // frame width, in
    intersection() {
        translate([-L, -W, BELT + 3]) cube([2 * L, 2 * W, zt - BELT - 3]);
        union() {
            // Side windows: greenhouse outline shrunk along x, minus B-pillar.
            difference() {
                gh([GH_LO[0] + m + 6, GH_LO[1] - m - 6, W],
                   [GH_HI[0] + m, GH_HI[1] - m, W]);
                translate([-14, -W, 0]) cube([5, 2 * W, H]);
            }
            // Windshield and rear window: outline shrunk along y.
            gh([-L, L, GH_LO[2] - m], [-L, L, GH_HI[2] - m]);
        }
    }
}

// Tire: flat-sided cylinder along y, hulled to a short flat at z = 0 so the
// underside of the tread never overhangs more than 45°.
module wheel(x, s) {
    translate([x, s * (W / 2 - 0.5 - WW / 2), 0])
    hull() {
        translate([0, 0, WR]) rotate([90, 0, 0]) cylinder(h = WW, r = WR, center = true);
        translate([-WR * 0.414, -WW / 2, 0]) cube([2 * WR * 0.414, WW, 0.01]);
    }
}

// Wheel well: round opening with a 45° pointed top (prints without support).
module well(x, s) {
    r = WR + GAP;
    translate([x, s * (W / 2 + 5), 0])
    rotate([90, 0, 0])
    linear_extrude(height = 2 * (5 + 3.5), center = true)
    hull() {
        translate([0, WR]) circle(r = r);
        translate([0, WR + r * sqrt(2)]) square(0.01, center = true);
    }
}

// The recess is cut in N thin layers, each one ending a step lower, so its
// top edge is a 45° staircase instead of a flat 0.4 mm ledge.
module window_recess(depth = mm2in(0.4), n = 4) {
    t = depth / n;
    for (i = [0 : n - 1])
        intersection() {
            difference() { gh(d = i * t - 0.01); gh(d = (i + 1) * t); }
            window_zones(H - 4 - (i + 1) * t);
        }
}

module car_detailed() {
    difference() {
        union() { lower_body(); gh(); }
        for (x = WX, s = [-1, 1]) well(x, s);
        window_recess();
    }
    for (x = WX, s = [-1, 1]) wheel(x, s);
}

module car_abstract() {
    // Block car: one chamfered body plus the tapered cabin.
    hull() {
        translate([-L / 2, -W / 2, 0]) cbox([L, W, BELT - 8], c = 6);
        translate([-L / 2 + 22, -W / 2, 0]) cbox([L - 44, W, BELT], c = 5);
    }
    gh();
}

module model() {
    if (DETAILED) car_detailed(); else car_abstract();
}

figure() model();
