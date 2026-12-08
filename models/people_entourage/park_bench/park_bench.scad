include <../../../lib/figure.scad>
// @name: Park Bench

// Slatted park bench, about 60 x 24 x 32 in. Real-world inches. Length
// along x, seat front at y = 0. Solid cast-style end frames with armrests,
// plus a leg frame in the middle, so the slats bridge at most about 26 in.
// Seat slats rest on the frames' seat rails, back slats on the leaning back
// posts.
// At 1:100 / 1:200 the slats merge into a solid seat and back.

L  = 60;                 // length
FT = mf(2.5);            // frame thickness (x)
SEAT_Z = 15.5;           // top of the seat rail (slats sit on it)
ST = mf(1.5);            // slat thickness
SG = mg(0.8);            // gap between slats

FRAME_X = [0, (L - FT) / 2, L - FT];

// Back post: hull of a foot block and a head block, so its front face
// leans back from (16, 16) to (21, 32) in (y, z).
BACK_LO = [16, 16];      // front face, bottom of the lean
BACK_HI = [21, 32];      // front face, top
TILT = atan((BACK_HI[0] - BACK_LO[0]) / (BACK_HI[1] - BACK_LO[1]));

module frame() {
    // front leg
    translate([0, 0.5, 0]) cbox([FT, mf(4), SEAT_Z], bottom = false);
    // back leg + leaning back post
    hull() {
        translate([0, 20 - mf(4), 0]) cbox([FT, mf(4), 16], bottom = false);
        translate([0, 21, 30]) cbox([FT, 3, 2]);
    }
    // seat rail (bridges the 11 in between the legs)
    translate([0, 0.5, SEAT_Z - mf(3)]) cbox([FT, 17, mf(3)]);
}

// End frame: the frame filled in solid below the seat, with a pointed
// (45°) opening between the legs, plus an armrest on a front post.
module end_frame() {
    frame();
    difference() {
        translate([0, 0.5, 0]) cbox([FT, 19.5, SEAT_Z], bottom = false);
        // opening: 10 in wide, 4 in tall sides, 45° peak
        translate([-1, 0, 0]) rotate([90, 0, 90]) linear_extrude(FT + 2)
            polygon([[5.5, -1], [15.5, -1], [15.5, 4], [10.5, 9], [5.5, 4]]);
    }
    if (DETAILED) {
        translate([0, 0.5, 0]) cbox([FT, 3, 25], bottom = false);    // arm post
        translate([0, 0.5, 23]) cbox([FT, 21, 2.5]);                  // armrest
    }
}

module seat_slats() {
    n = 4;
    d = 18;                                     // seat depth covered
    sw = (d - (n - 1) * SG) / n;
    for (i = [0 : n - 1])
        translate([0, i * (sw + SG), SEAT_Z - 0.01]) cbox([L, sw, ST]);
}

// Back slats lie on the posts' front face, tilted back by TILT.
module back_slats() {
    n = 3;
    len = (BACK_HI[1] - BACK_LO[1]) / cos(TILT);   // along the face
    s0 = 2; s1 = len - 1;
    sh = (s1 - s0 - (n - 1) * SG) / n;
    translate([0, BACK_LO[0], BACK_LO[1]]) rotate([-TILT, 0, 0])
        for (i = [0 : n - 1])
            translate([0, -ST + 0.3, s0 + i * (sh + SG)]) cbox([L, ST, sh]);
}

module bench_abstract() {
    for (x = [FRAME_X[0], FRAME_X[2]]) translate([x, 0, 0]) end_frame();
    translate([FRAME_X[1], 0, 0]) frame();
    translate([0, 0, SEAT_Z - 0.01]) cbox([L, 18, ST]);
    translate([0, BACK_LO[0], BACK_LO[1]]) rotate([-TILT, 0, 0])
        translate([0, -ST + 0.3, 1]) cbox([L, ST, 15]);
}

module model() {
    if (DETAILED) {
        for (x = [FRAME_X[0], FRAME_X[2]]) translate([x, 0, 0]) end_frame();
        translate([FRAME_X[1], 0, 0]) frame();
        seat_slats();
        back_slats();
    } else bench_abstract();
}

figure() model();
