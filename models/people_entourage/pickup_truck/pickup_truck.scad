include <../../../lib/figure.scad>
// @name: Pickup Truck

// Full-size crew-cab pickup with an open bed, about 230 x 80 x 75 in.
// Real-world inches. Length along x (front at +x), width along y. Built
// like the sedan (models/people_entourage/car): chamfered lower body, tapered
// cab greenhouse, wheels in 45°-topped wells; the bed is an open box cut
// into the lower body, with wheel humps inside.

L  = 230;    // overall length
W  = 80;     // overall width
H  = 75;     // cab roof height
BELT = 46;   // beltline: top of the hood and bed rails
CLR  = 13;   // body underside at the sides

WR  = 16;    // wheel radius (32 in tire)
WW  = 10;    // tire width
WX  = [-62, 78];                    // wheel centres along x (rear, front)
GAP = mg(1.5);                      // wheel-well clearance

CAB_X  = -36;           // back of the cab = front of the bed
WALL   = mf(2.5);       // bed wall thickness
BED_Z  = 30;            // bed floor height

module lower_body() {
    hull() {
        translate([-L / 2, -W / 2, CLR]) cbox([L, W, BELT - CLR - 8], c = 5);
        translate([-L / 2, -W / 2, CLR]) cbox([L - 22, W, BELT - CLR], c = 3);
        translate([-L / 2 + CLR, -W / 2 + CLR, 0])
            cube([L - 2 * CLR, W - 2 * CLR, 0.01]);
    }
}

// Cab greenhouse: lo/hi = [x0, x1, half-width] at the beltline / roof.
GH_LO = [CAB_X, 44, W / 2 - 3];
GH_HI = [CAB_X + 3, 12, W / 2 - 8];
module gh(lo = GH_LO, hi = GH_HI, d = 0, z0 = BELT - 6) {
    hull() {
        translate([lo[0] + d, -lo[2] + d, z0])
            cube([lo[1] - lo[0] - 2 * d, 2 * (lo[2] - d), 0.01]);
        translate([hi[0] + d, -hi[2] + d, H - 3 - d])
            cbox([hi[1] - hi[0] - 2 * d, 2 * (hi[2] - d), 3], c = 2);
    }
}

// Window zones: two side windows per side (B-pillar), windshield, back glass.
module window_zones(zt = H - 4) {
    m = 5;
    intersection() {
        translate([-L, -W, BELT + 3]) cube([2 * L, 2 * W, zt - BELT - 3]);
        union() {
            difference() {
                gh([GH_LO[0] + m + 1, GH_LO[1] - m - 6, W],
                   [GH_HI[0] + m, GH_HI[1] - m, W]);
                translate([-4, -W, 0]) cube([5, 2 * W, H]);
            }
            gh([-L, L, GH_LO[2] - m], [-L, L, GH_HI[2] - m]);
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
            window_zones(H - 4 - (i + 1) * t);
        }
}

// Open bed: cavity down to the bed floor (open top, no overhang).
module bed_cavity() {
    translate([-L / 2 + WALL, -W / 2 + WALL, BED_Z])
        cube([CAB_X - WALL - (-L / 2 + WALL), W - 2 * WALL, H]);
}

// Wheel humps inside the bed over the rear wheels (the wells cut through
// the bed walls into them).
module humps() {
    r = WR + GAP;
    for (s = [-1, 1])
        translate([WX[0] - r - 3, s > 0 ? W / 2 - WALL - 9 : -W / 2 + WALL - 0.5, BED_Z - 1])
            cbox([2 * (r + 3), 9.5, WR + r * sqrt(2) + 3 - BED_Z + 1], bottom = false);
}

// Tailgate seam: a shallow groove across the back, just below the rail.
module tailgate_seam() {
    g = mg(0.8);
    translate([-L / 2 - 1, -W / 2 + 4, BELT - 6]) cube([1 + mm2in(0.4), W - 8, g]);
}

module pickup_detailed() {
    difference() {
        union() {
            difference() { union() { lower_body(); gh(); } bed_cavity(); }
            humps();
        }
        for (x = WX, s = [-1, 1]) well(x, s);
        window_recess();
        tailgate_seam();
    }
    for (x = WX, s = [-1, 1]) wheel(x, s);
}

module pickup_abstract() {
    difference() {
        union() {
            hull() {
                translate([-L / 2, -W / 2, 0]) cbox([L, W, BELT - 8], c = 6);
                translate([-L / 2, -W / 2, 0]) cbox([L - 22, W, BELT], c = 5);
            }
            gh();
        }
        bed_cavity();
    }
}

module model() {
    if (DETAILED) pickup_detailed(); else pickup_abstract();
}

figure() model();
