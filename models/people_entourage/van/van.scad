include <../../../lib/figure.scad>
// @name: Delivery Van

// High-roof cargo / delivery van, about 200 x 78 x 80 in. Real-world
// inches. Length along x (front at +x), width along y. Built like the sedan
// (models/people_entourage/car): a short sloped nose, then one tall boxy
// body back to a near-vertical rear. Glass only in the cab (windshield and
// cab doors); the cargo sides carry a shallow sliding-door seam.

L  = 200;    // overall length
W  = 78;     // overall width
H  = 80;     // roof height
BELT = 40;   // beltline (hood top)
CLR  = 10;   // body underside at the sides

WR  = 14;    // wheel radius (28 in tire)
WW  = 9;     // tire width
WX  = [-60, 64];                    // wheel centres along x
GAP = mg(1.5);

module lower_body() {
    hull() {
        translate([-L / 2, -W / 2, CLR]) cbox([L, W, 18], c = 5);
        translate([-L / 2, -W / 2, CLR]) cbox([L - 20, W, BELT - CLR], c = 3);
        translate([-L / 2 + CLR, -W / 2 + CLR, 0])
            cube([L - 2 * CLR, W - 2 * CLR, 0.01]);
    }
}

// Upper body: lo/hi = [x0, x1, half-width] at the beltline / roof.
GH_LO = [-L / 2 + 0.5, L / 2 - 26, W / 2 - 1.5];
GH_HI = [-L / 2 + 2,   L / 2 - 52, W / 2 - 4.5];
module gh(lo = GH_LO, hi = GH_HI, d = 0, z0 = BELT - 6) {
    hull() {
        translate([lo[0] + d, -lo[2] + d, z0])
            cube([lo[1] - lo[0] - 2 * d, 2 * (lo[2] - d), 0.01]);
        translate([hi[0] + d, -hi[2] + d, H - 3 - d])
            cbox([hi[1] - hi[0] - 2 * d, 2 * (hi[2] - d), 3], c = 2);
    }
}

CAB_BACK = L / 2 - 84;   // rear edge of the cab door glass
module window_zones(zt = H - 6) {
    m = 5;
    intersection() {
        translate([-L, -W, BELT + 3]) cube([2 * L, 2 * W, zt - BELT - 3]);
        union() {
            // Cab door glass (vertical rear edge).
            gh([CAB_BACK, GH_LO[1] - m - 4, W], [CAB_BACK, GH_HI[1] - m, W]);
            // Windshield only (front half).
            intersection() {
                gh([-L, L, GH_LO[2] - m], [-L, L, GH_HI[2] - m]);
                translate([0, -W, 0]) cube([L, 2 * W, H]);
            }
        }
    }
}

module wheel(x, s) {
    translate([x, s * (W / 2 - 0.5 - WW / 2), 0])
    hull() {
        translate([0, 0, WR]) rotate([90, 0, 0]) cylinder(h = WW, r = WR, center = true);
        translate([-WR * 0.414, -WW / 2, 0]) cube([2 * WR * 0.414, WW, 0.01]);
    }
}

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

module window_recess(depth = mm2in(0.4), n = 4) {
    t = depth / n;
    for (i = [0 : n - 1])
        intersection() {
            difference() { gh(d = i * t - 0.01); gh(d = (i + 1) * t); }
            window_zones(H - 6 - (i + 1) * t);
        }
}

// Door seams: thin vertical grooves (sliding door on both sides, split
// rear doors). Vertical slots, so no overhang.
module seams() {
    g = mg(0.8);
    dz = mm2in(0.4);
    // Sliding door edges: slots through a dz-thick skin of the body.
    for (x = [CAB_BACK - 4, CAB_BACK - 50])
        intersection() {
            translate([x, -W, CLR + 4]) cube([g, 2 * W, H - 8 - CLR - 4]);
            union() {
                difference() { gh(d = -0.01); gh(d = dz); }
                difference() {
                    translate([-L, -W, 0]) cube([2 * L, 2 * W, BELT]);
                    translate([-L, -W / 2 + dz, 0]) cube([2 * L, W - 2 * dz, BELT]);
                }
            }
        }
    // Rear door split.
    translate([-L / 2 - 1, -g / 2, CLR + 4]) cube([1 + dz + 0.5, g, H - 8 - CLR - 4]);
}

module van_detailed() {
    difference() {
        union() { lower_body(); gh(); }
        for (x = WX, s = [-1, 1]) well(x, s);
        window_recess();
        seams();
    }
    for (x = WX, s = [-1, 1]) wheel(x, s);
}

module van_abstract() {
    hull() {
        translate([-L / 2, -W / 2, 0]) cbox([L, W, BELT - 8], c = 6);
        translate([-L / 2, -W / 2, 0]) cbox([L - 20, W, BELT], c = 5);
    }
    gh();
}

module model() {
    if (DETAILED) van_detailed(); else van_abstract();
}

figure() model();
