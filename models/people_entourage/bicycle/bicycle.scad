include <../../../lib/figure.scad>
// @name: Bicycle
// @scales: 50 100

// City / road bicycle, about 68 in long and 40 in tall, standing on a thin
// base plate. Real-world inches. Length along x (front at +x).
//
// The bike is a flat side profile (wheels as solid discs, frame as tubes)
// extruded to the minimum printable thickness, standing upright on the
// plate. The cranks point straight down to the plate, so the bottom bracket
// is supported. Handlebar and saddle are wider than the frame; their
// undersides taper at 45° back to the frame thickness.

T   = mf(1.6);                 // tube size in the side profile
TY  = mf(1.6);                 // frame / disc thickness across the bike (y)
TT  = TY + 2 * mm2in(0.3);     // tire ring thickness (stands proud of the disc)

R   = 13.5;                    // wheel radius (27 in)
AX  = [-20.5, 20.5];           // axle x (rear, front)
BB  = [-4, 11];                // bottom bracket [x, z]
S   = [-10, 29];               // seat cluster
HT  = [13, 31];                // head tube top
HB  = [15.5, 25];              // head tube bottom
BAR = [11.5, 35];              // handlebar
SAD = [-11, 33];               // saddle (top of seat post)

PT  = mf(1.6);                 // base plate thickness
PW  = max(12, mm2in(6));       // base plate width (y)
PL  = 78;                      // base plate length
SINK = 0.5;                    // bike sinks this far into the plate

// 2D helpers in the side (x, z) plane.
module tube(a, b, d = T) { hull() { translate(a) circle(d = d); translate(b) circle(d = d); } }
// Disc with 45° tangent flats meeting at the ground, so it prints.
module disc2d(c, r) {
    hull() {
        translate(c) circle(r = r);
        translate([c[0] - 0.414 * r, c[1] - r]) square([0.828 * r, 0.01]);
    }
}

module frame2d() {
    tube(BB, S);                         // seat tube
    tube(S, SAD);                        // seat post
    tube(S, HT);                         // top tube
    tube(HT, HB, T * 1.3);               // head tube
    tube(BB, [HB[0] - 0.5, HB[1] + 0.5], T * 1.2);   // down tube
    tube(HB, [AX[1], R]);                // fork
    tube(S, [AX[0], R]);                 // seat stays
    tube(BB, [AX[0], R]);                // chain stays
    tube(HT, BAR);                       // stem
    tube(BB, [BB[0], 0], T);             // crank, down to the ground
    translate([BB[0] - 2.5, 0]) square([5, T]);   // pedal on the ground
    translate(BB) circle(r = DETAILED ? 3.5 : max(3.5, T));   // chainring
}

module xz(h) {   // extrude a 2D (x, z) profile to thickness h, centred on y
    rotate([90, 0, 0]) linear_extrude(height = h, center = true) children();
}

module bike() {
    // wheels: disc + proud tire ring + hub
    for (x = AX) {
        xz(TY) disc2d([x, R], R);
        if (DETAILED) {
            xz(TT) difference() {
                disc2d([x, R], R);
                translate([x, R]) circle(r = R - mf(1.6));
            }
            xz(TT) translate([x, R]) circle(r = 2);
        }
    }
    xz(TY) frame2d();
    // saddle: 6 in wide, underside tapered at 45° to the seat post
    sw = 6;
    hull() {
        translate([SAD[0] - 4, -sw / 2, SAD[1]]) cube([10, sw, mf(1.2)]);
        translate([SAD[0] - 4, -TY / 2, SAD[1] - (sw - TY) / 2]) cube([10, TY, 0.01]);
    }
    // handlebar: 18 in wide, a 45° gusset under it down the stem
    bw = DETAILED ? 18 : 14;
    hull() {
        translate([BAR[0] - T / 2, -bw / 2, BAR[1] - T / 2]) cube([T, bw, T]);
        translate([BAR[0] - T / 2, -TY / 2, BAR[1] - T / 2 - (bw - TY) / 2]) cube([T, TY, 0.01]);
    }
}

module model() {
    translate([-PL / 2, -PW / 2, 0]) cbox([PL, PW, PT], bottom = false);
    translate([0, 0, PT - SINK]) bike();
}

figure() model();
