include <../../../lib/figure.scad>
// @name: SUV

// Generic mid-size SUV, about 190 x 76 x 70 in. Real-world inches.
// Length along x (front at +x), width along y. Same construction as the
// sedan (models/people_entourage/car) with a tall, boxy two-box body.

L  = 190;    // overall length
W  = 76;     // overall width
H  = 68;     // roof height (roof rails add about 2 in)
BELT = 42;   // beltline: top of the lower body
CLR  = 12;   // body underside at the sides (ground clearance look)

WR  = 15;    // wheel radius (30 in tire)
WW  = 9;     // tire width
WB  = 112;   // wheelbase
WX  = [-WB / 2 + 2, WB / 2 + 2];   // wheel centres along x
GAP = mg(1.5);                      // wheel-well clearance around the tire

// Lower body: full-length box with a high, short hood and an almost vertical
// tailgate, hulled down at 45° to an inset flat underbody.
module lower_body() {
    hull() {
        translate([-L / 2, -W / 2, CLR]) cbox([L, W, 20], c = 6);
        translate([-L / 2 + 1, -W / 2, CLR]) cbox([L - 18, W, BELT - CLR], c = 4);
        translate([-L / 2 + CLR, -W / 2 + CLR, 0])
            cube([L - 2 * CLR, W - 2 * CLR, 0.01]);
    }
}

// Greenhouse (cabin): tapered hull from the beltline to the roof, running
// almost to the tailgate. lo/hi: [x0, x1, half-width] at beltline / roof.
GH_LO = [-L / 2 + 2, 46, W / 2 - 3];
GH_HI = [-L / 2 + 7, 14, W / 2 - 7];
module gh(lo = GH_LO, hi = GH_HI, d = 0, z0 = BELT - 6) {
    hull() {
        translate([lo[0] + d, -lo[2] + d, z0])
            cube([lo[1] - lo[0] - 2 * d, 2 * (lo[2] - d), 0.01]);
        translate([hi[0] + d, -hi[2] + d, H - 3 - d])
            cbox([hi[1] - hi[0] - 2 * d, 2 * (hi[2] - d), 3], c = 2);
    }
}

// Window zones: side glass with B- and D-pillars, windshield and tail glass.
module window_zones(zt = H - 4) {
    m = 5;   // frame width, in
    intersection() {
        translate([-L, -W, BELT + 3]) cube([2 * L, 2 * W, zt - BELT - 3]);
        union() {
            difference() {
                gh([GH_LO[0] + m + 2, GH_LO[1] - m - 6, W],
                   [GH_HI[0] + m, GH_HI[1] - m, W]);
                translate([-12, -W, 0]) cube([5, 2 * W, H]);    // B-pillar
                translate([-56, -W, 0]) cube([5, 2 * W, H]);    // C-pillar
            }
            gh([-L, L, GH_LO[2] - m], [-L, L, GH_HI[2] - m]);
        }
    }
}

// Tire: flat-sided cylinder along y with a short 45° flat at z = 0.
module wheel(x, s) {
    translate([x, s * (W / 2 - 0.5 - WW / 2), 0])
    hull() {
        translate([0, 0, WR]) rotate([90, 0, 0]) cylinder(h = WW, r = WR, center = true);
        translate([-WR * 0.414, -WW / 2, 0]) cube([2 * WR * 0.414, WW, 0.01]);
    }
}

// Wheel well: round opening with a 45° pointed top.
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

// Window recess cut in thin layers, each ending a step lower (45° top edge).
module window_recess(depth = mm2in(0.4), n = 4) {
    t = depth / n;
    for (i = [0 : n - 1])
        intersection() {
            difference() { gh(d = i * t - 0.01); gh(d = (i + 1) * t); }
            window_zones(H - 4 - (i + 1) * t);
        }
}

// Roof rails along the roof edges.
module roof_rails() {
    rw = mf(1.6);
    for (s = [-1, 1])
        translate([GH_HI[0] + 8, s * (GH_HI[2] - 5) - rw / 2, H - 0.5])
            cbox([GH_HI[1] - GH_HI[0] - 16, rw, mf(1.6) + 0.5]);
}

module suv_detailed() {
    difference() {
        union() { lower_body(); gh(); }
        for (x = WX, s = [-1, 1]) well(x, s);
        window_recess();
    }
    for (x = WX, s = [-1, 1]) wheel(x, s);
    roof_rails();
}

module suv_abstract() {
    hull() {
        translate([-L / 2, -W / 2, 0]) cbox([L, W, BELT - 8], c = 6);
        translate([-L / 2 + 1, -W / 2, 0]) cbox([L - 18, W, BELT], c = 5);
    }
    gh();
}

module model() {
    if (DETAILED) suv_detailed(); else suv_abstract();
}

figure() model();
