include <../../../lib/figure.scad>
// @name: School Bus (Type C)
// @scales: 50 100 200

// Conventional (type C) school bus, about 420 x 96 x 125 in. Real-world
// inches. Length along x (front at +x), width along y; the entry door is
// on the right (-y) side. Built like the van and car in people_entourage:
// a tall boxy body and a lower hood, hulled down at 45° to an inset flat
// underbody, with pointed-arch wheel wells and wheels hulled to the ground.
// At 1:50: window band with pillars, windshield, door, rear emergency door
// and windows as shallow recesses with 45° tops, plus V-groove rub-rail
// stripes. At 1:100 / 1:200 the body and hood are plain blocks.
L  = 420;  W = 96;  H = 125;
HOOD = 62;               // hood length (bumper to windshield base)
HOOD_Z = 62;             // hood top
CLR = 16;                // body underside at the sides
XF = L / 2 - HOOD;       // body front (windshield plane)
WR = 20;  WW = 11;       // tires (40 in)
WX = [L / 2 - 40, -88];  // axle positions
GAP = mg(1.5);
RD = mm2in(0.45);        // recess depth (window, door)

module body_shell() {
    hull() {
        translate([-L / 2, -W / 2, CLR]) cbox([XF + L / 2, W, H - CLR], c = 5);
        translate([-L / 2 + CLR, -W / 2 + CLR, 0]) cube([XF + L / 2 - 2 * CLR, W - 2 * CLR, 0.01]);
    }
    // Hood and front fenders.
    hull() {
        translate([XF - 6, -W / 2 + 7, CLR]) cbox([HOOD + 2, W - 14, HOOD_Z - CLR], c = 5);
        translate([XF - 6, -W / 2 + 7 + CLR, 0]) cube([HOOD - 8, W - 14 - 2 * CLR, 0.01]);
    }
    hull() {
        translate([XF - 6, -W / 2, CLR]) cbox([HOOD - 4, W, 46 - CLR], c = 4);
        translate([XF - 6 + CLR, -W / 2 + CLR, 0]) cube([HOOD - 4 - 2 * CLR, W - 2 * CLR, 0.01]);
    }
    // Bumper.
    hull() {
        translate([L / 2 - 6, -W / 2 + 1, 16]) cbox([7, W - 2, 10], c = 2);
        translate([L / 2 - 6, -W / 2 + 11, 6]) cube([1, W - 22, 0.01]);
    }
}

// Recess cutters with a 45° top edge (floors face up, so no overhang).
module side_recess(x0, x1, z0, z1, s, d = RD) {
    y = s > 0 ? W / 2 : -W / 2;
    hull() {
        translate([x0, s > 0 ? y - d : y - 1, z0]) cube([x1 - x0, d + 1, z1 - z0 - d]);
        translate([x0, s > 0 ? y : y - 1, z0]) cube([x1 - x0, 1, z1 - z0]);
    }
}
module end_recess(xf, y0, y1, z0, z1, s, d = RD) {   // s = +1 front face, -1 rear
    hull() {
        translate([s > 0 ? xf - d : xf - 1, y0, z0]) cube([d + 1, y1 - y0, z1 - z0 - d]);
        translate([s > 0 ? xf : xf - 1, y0, z0]) cube([1, y1 - y0, z1 - z0]);
    }
}
// Horizontal V groove along x at height z on side s.
module stripe(x0, x1, z, s) {
    a = mm2in(0.5);
    translate([x0, s * W / 2, z]) rotate([45, 0, 0]) translate([0, -a / 2, -a / 2]) cube([x1 - x0, a, a]);
}
module vslot(x, z0, z1, s) {
    g = mg(0.6);
    translate([x - g / 2, s > 0 ? W / 2 - RD : -W / 2 - 1, z0]) cube([g, RD + 1, z1 - z0]);
}

DOOR = [XF - 31, XF - 4];      // entry door (x), right side
WIN_Z = [70, 98];

module details() {
    // Passenger windows on both sides.
    x0 = -L / 2 + 14;  x1 = XF - 36;  n = 10;  p = (x1 - x0) / n;
    for (s = [-1, 1], i = [0 : n - 1])
        side_recess(x0 + i * p + 2, x0 + (i + 1) * p - 2, WIN_Z[0], WIN_Z[1], s);
    // Driver's window (left) and the entry door (right) with its split.
    side_recess(XF - 31, XF - 6, WIN_Z[0], WIN_Z[1], 1);
    side_recess(DOOR[0], DOOR[1], 20, 100, -1);
    vslot((DOOR[0] + DOOR[1]) / 2, 20, 100, -1);
    // Rub-rail stripes (stop at the door on the right side).
    for (z = [30, 46, 63]) {
        stripe(-L / 2 - 1, XF + 1, z, 1);
        stripe(-L / 2 - 1, DOOR[0] - 1, z, -1);
        stripe(DOOR[1] + 1, XF + 1, z, -1);
    }
    stripe(-L / 2 - 1, XF + 1, 104, 1);
    stripe(-L / 2 - 1, DOOR[0] - 1, 104, -1);
    stripe(DOOR[1] + 1, XF + 1, 104, -1);
    // Windshield (two panes) on the body front.
    for (y = [[-W / 2 + 6, -1], [1, W / 2 - 6]])
        end_recess(XF, y[0], y[1], 68, H - 10, 1);
    // Rear: emergency door with a window, and two rear windows.
    end_recess(-L / 2, -15, 15, 26, 104, -1, RD / 2);
    end_recess(-L / 2, -12, 12, 72, 100, -1);
    for (y = [[-W / 2 + 7, -19], [19, W / 2 - 7]]) end_recess(-L / 2, y[0], y[1], 72, 100, -1);
    // Grille and headlights on the hood front.
    end_recess(L / 2, -18, 18, 30, HOOD_Z - 6, 1);
    for (y = [[-W / 2 + 10, -W / 2 + 20], [W / 2 - 20, W / 2 - 10]]) end_recess(L / 2 - 4, y[0], y[1], 34, 42, 1);
}

module wheel(x, s) {
    translate([x, s * (W / 2 - 1 - WW / 2), 0])
    hull() {
        translate([0, 0, WR]) rotate([90, 0, 0]) cylinder(h = WW, r = WR, center = true);
        translate([-WR * 0.414, -WW / 2, 0]) cube([2 * WR * 0.414, WW, 0.01]);
    }
}
module well(x, s) {
    r = WR + GAP;
    translate([x, s * (W / 2 + 5), 0]) rotate([90, 0, 0])
    linear_extrude(height = 2 * (5 + 3 + WW / 2 + 2), center = true)
    hull() {
        translate([0, WR]) circle(r = r);
        translate([0, WR + r * sqrt(2)]) square(0.01, center = true);
    }
}

module bus_detailed() {
    difference() {
        body_shell();
        for (x = WX, s = [-1, 1]) well(x, s);
        details();
    }
    for (x = WX, s = [-1, 1]) wheel(x, s);
    // Roof hatches (low, chamfered).
    for (x = [-80, 40]) translate([x, -12, H - 0.5]) cbox([24, 24, 2], c = 0.8);
}

module bus_abstract() {
    translate([-L / 2, -W / 2, 0]) cbox([XF + L / 2, W, H], c = 5);
    hull() {
        translate([XF - 6, -W / 2, 0]) cbox([HOOD + 6, W, 46], c = 4);
        translate([XF - 6, -W / 2 + 7, 0]) cbox([HOOD + 2, W - 14, HOOD_Z], c = 5);
    }
}

module model() { if (DETAILED) bus_detailed(); else bus_abstract(); }

figure() model();
