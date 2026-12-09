include <../../../lib/figure.scad>
// @name: Ping Pong Table

// Generic table tennis table, real-world inches. x = length (108), y =
// width (60), z = height (30 to the playing surface). Net is 6 tall.
// The top's edge is chamfered 45° underneath; five folding-leg frames (panel
// frames with 45° knee braces) keep every bridge under the top short.
W = 108;  D = 60;  H = 30;
TT = mf(1);                  // top thickness
F = mf(1.5);                 // frame panel thickness
NET_H = 6;
NET_T = mf(0.5);
FRAMES = [2, 28, W / 2 - F / 2, W - 28 - F, W - 2 - F];
FY = 4;                      // frame inset from the long edges

// One leg frame in the y-z plane at x: two openings with 45° knee braces.
module frame(x) {
    ztop = H - TT + 0.5;
    post = 3;  foot = 3;
    ow = (D - 2 * FY - 3 * post) / 2;     // opening width
    difference() {
        translate([x, FY, 0]) cbox([F, D - 2 * FY, ztop], c = 0.5);
        for (i = [0, 1]) {
            y0 = FY + post + i * (ow + post);
            translate([x - 1, 0, 0]) rotate([90, 0, 90]) linear_extrude(F + 2)
                polygon([[y0, foot], [y0 + ow, foot], [y0 + ow, 13],
                         [y0 + ow - 8, 21], [y0 + 8, 21], [y0, 13]]);
        }
    }
    // Floor runner (foot) a little wider than the frame.
    translate([x - 1, FY - 1, 0]) cbox([F + 2, D - 2 * FY + 2, 1.6], c = 0.5);
}

module top() {
    difference() {
        hull() {
            translate([0, 0, H - TT]) cbox([W, D, TT], bottom = false);
            translate([2, 2, H - TT - 2]) cube([W - 4, D - 4, 0.01]);
        }
        if (DETAILED) {
            // Centre line groove along the length.
            g = mg(0.6);
            translate([-1, D / 2 - g / 2, H - 0.4]) cube([W + 2, g, 1]);
        }
    }
}

module net() {
    translate([W / 2 - NET_T / 2, 0, H - 0.5]) cbox([NET_T, D, NET_H + 0.5], c = 0.3);
    // Posts clamped over the side edges; their undersides are 45°.
    for (s = [0, 1]) translate([W / 2 - 1.2, s ? D : 0, 0]) mirror([0, s, 0]) hull() {
        translate([0, -2, H - TT]) cbox([2.4, 2.5, NET_H + TT + 0.5], c = 0.4);
        translate([0, 0, H - TT - 2]) cube([2.4, 0.5, 1]);
    }
}

module model() {
    top();
    if (DETAILED) {
        for (x = FRAMES) frame(x);
        net();
    } else {
        // Solid base under a 45° apron; net as a ridge.
        s = 12;
        translate([s, s, 0]) cbox([W - 2 * s, D - 2 * s, H - TT - s + 2], bottom = false);
        hull() {
            translate([s, s, H - TT - s]) cube([W - 2 * s, D - 2 * s, 0.01]);
            translate([0, 0, H - TT]) cube([W, D, 0.01]);
        }
        translate([W / 2 - NET_T / 2, 0, H - 0.5]) cbox([NET_T, D, NET_H + 0.5]);
    }
}

figure() model();
