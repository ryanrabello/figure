include <../../../lib/figure.scad>
// @name: Lifeguard Chair

// Lifeguard stand: a seat platform 6 ft up on two A-frame sides (front leg
// raked as the ladder) standing on skid runners, with 45° X braces, ladder
// rungs between the front legs, a slatted backrest and side arms. Rungs and
// the platform bridge between the two side frames (about 23 in); the braces
// are no flatter than 45°.
W = 30;                     // overall width (x)
T = 3.5;                    // lumber (4x4)
SZ = 72;                    // seat platform top
PLAT = 3;                   // platform thickness
FY = [0, 14];               // front leg: y at the ground, y at the top
BY = [46, 30];              // back leg
RUN = [-4, 50];             // skid runner extent (y)
RUN_H = 4;

function fy(z) = FY[0] + (FY[1] - FY[0]) * z / (SZ - PLAT);   // front leg y
function by(z) = BY[0] + (BY[1] - BY[0]) * z / (SZ - PLAT);   // back leg y

module bar(a, b, d = T) { hull() { translate(a) square(d, center = true); translate(b) square(d, center = true); } }

module side2d() {
    zt = SZ - PLAT;
    bar([fy(T / 2), T / 2], [fy(zt), zt - T / 2]);
    bar([by(T / 2), T / 2], [by(zt), zt - T / 2]);
    translate([RUN[0], 0]) square([RUN[1] - RUN[0], RUN_H]);                // runner
    translate([fy(zt) - T / 2, zt - T]) square([by(zt) - fy(zt) + T, T]);  // top rail
    // X braces, steeper than 45°
    z0 = RUN_H + 2;  z1 = 46;
    bar([fy(z0) + T / 2, z0], [by(z1) - T / 2, z1], T * 0.8);
    bar([by(z0) - T / 2, z0], [fy(z1) + T / 2, z1], T * 0.8);
}

module model() {
    // side frames
    for (x = [0, W - T]) translate([x, 0, 0]) rotate([90, 0, 90]) linear_extrude(T) side2d();
    // ladder rungs on the front legs (the last one is the footrest)
    for (z = [14 : 12 : 62]) translate([T - 0.5, fy(z) - 1, z - 0.8]) cbox([W - 2 * T + 1, 2.5, mf(1.6)], bottom = false);
    // seat platform
    py0 = fy(SZ - PLAT) - T / 2;  py1 = by(SZ - PLAT) + T / 2;
    translate([0, py0, SZ - PLAT]) cbox([W, py1 - py0, PLAT], bottom = false);
    // seat cushion, back and arms
    if (DETAILED) translate([T + 0.5, py0 + 1, SZ - 0.01]) cbox([W - 2 * T - 1, py1 - py0 - 5, 2.5], c = 0.8, bottom = false);
    translate([0, py1 - 2.5, SZ - 0.01]) difference() {
        cbox([W, 2.5, 28], bottom = false);
        if (DETAILED) for (x = [7 : 4 : W - 6])
            translate([x - mg(1) / 2, -1 + mm2in(0.3), 4]) cube([mg(1), 1, 21]);
    }
    for (x = [0, W - 2.5]) translate([x, py0 + 1, SZ - 0.01]) cbox([2.5, py1 - py0 - 1, 11], bottom = false);
}

figure() model();
