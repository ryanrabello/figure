include <../../../lib/figure.scad>
// @name: Forklift

// Counterbalance forklift, rear at x = 0, forks pointing +x and resting on
// the floor. Wheels are partly sunk into the body and get a flat tyre
// contact patch whose sides rise at 45°, so they print without supports.
L   = 90;    // length without forks
W   = 45;    // width
H   = 85;    // top of overhead guard
FL  = 42;    // fork length

MX  = 76;    // mast rear face
MD  = mf(5); // mast rail depth (x)
CX  = MX + MD;        // carriage rear face
CD  = mf(3);          // carriage thickness
FX  = CX + CD;        // fork shank rear face

PST = mf(2.5);        // guard post section
GX0 = 16; GX1 = 66;   // guard post x positions (rear, front)
RT  = mf(2);          // guard roof thickness

// Wheel with axis along y, flat 45° contact patch. y0 = outer face.
module wheel(x, r, w, y0) {
    k = ch([2*r, 2*r, w]);
    translate([x, y0 + w, r]) rotate([90, 0, 0])
    hull() {
        translate([0, 0, k]) cylinder(h = w - 2*k, r = r);
        cylinder(h = w, r = r - k);
        // 45° tangents meet the floor at +-0.414 r
        translate([-0.414 * r + k, -r, 0]) cube([2 * (0.414 * r - k), 0.01, w]);
    }
    // hub
    if (DETAILED) for (s = [0, 1]) translate([x, s ? y0 + w : y0, r])
        rotate([s ? -90 : 90, 0, 0]) cylinder(h = 0.6, r1 = r * 0.45, r2 = r * 0.45 - 0.6);
}

module body() {
    // lower chassis sits on the floor between the wheels, then flares out
    // at 45° to the full-width upper body.
    hull() {
        translate([8, 10, 0]) cbox([MX - 6, W - 20, 8], bottom = false);
        translate([4, 0, 18]) cbox([MX - 4 + 1, W, 16]);
    }
    // counterweight: rounded rear, taller than the deck
    hull() {
        translate([22, 0, 18]) cbox([4, W, 26]);
        translate([16, W/2, 18]) scale([1, W / 32, 1]) ccyl(h = 26, r = 16);
        translate([8, 10, 0]) cbox([14, W - 20, 8], bottom = false);
    }
}

module cab() {
    // engine hood with seat
    translate([12, 4, 30]) cbox([28, W - 8, 10]);
    translate([24, 11, 38]) cbox([14, W - 22, 4]);              // seat cushion
    translate([24, 11, 38]) cbox([4, W - 22, 16]);              // backrest
    // cowl / dash and steering
    translate([56, 6, 30]) cbox([12, W - 12, 14]);
    translate([56, W/2, 43]) {
        ccyl(h = 6, r = mf(1.6));                                // column
        translate([0, 0, 5]) cylinder(h = 5.5, r1 = 1.5, r2 = 7); // 45° wheel
    }
    // overhead guard posts
    for (x = [GX0, GX1]) for (y = [2, W - 2 - PST])
        translate([x, y, 28]) cbox([PST, PST, H - 28 - RT + 0.5], bottom = false);
    // roof: perimeter frame plus slats running front to back (bridges)
    // (flush with the post faces: no cantilever)
    translate([GX0, 2, H - RT]) difference() {
        rl = GX1 - GX0 + PST; rw = W - 4;
        cbox([rl, rw, RT]);
        n = 4; inner = rw - 2 * 4; sw = mf(2);
        gap = (inner - (n - 1) * sw) / n;
        for (i = [0 : n - 1]) translate([5, 4 + i * (gap + sw), -1])
            cube([rl - 10, gap, RT + 2]);
    }
}

module mast() {
    // two rails from floor to top, joined by cross bars
    for (y = [8, W - 8 - mf(4)]) translate([MX - 1, y, 0])
        cbox([MD + 1, mf(4), H - 4], bottom = false);
    for (z = [24, 52, H - 10]) translate([MX, 8, z]) cbox([MD, W - 16, 4]);
    // carriage with load backrest
    translate([CX - 0.5, 4, 0]) cbox([CD + 0.5, W - 8, 8], bottom = false);
    translate([CX - 0.5, 4, 18]) cbox([CD + 0.5, W - 8, 4]);
    for (y = [4, 15, W/2 - 1.5, W - 18, W - 7]) translate([CX - 0.5, y, 0])
        cbox([CD + 0.5, 3, 48], bottom = false);
    translate([CX - 0.5, 4, 45]) cbox([CD + 0.5, W - 8, 3]);
}

module forks() {
    ft = mf(1.75); fw = 4;
    for (y = [9, W - 9 - fw]) translate([FX - 0.5, y, 0]) {
        cbox([FL + 0.5, fw, ft], bottom = false);                 // tine
        cbox([2, fw, 22], bottom = false);                         // shank
    }
}

module model() {
    if (DETAILED) {
        body();
        cab();
        mast();
        forks();
        wheel(63, 11, 9, 0);              // front (drive) wheels
        wheel(63, 11, 9, W - 9);
        wheel(17, 9, 7, 1);               // rear (steer) wheels
        wheel(17, 9, 7, W - 8);
    } else {
        // massing: chassis, guard volume, mast slab, fork plate
        cbox([MX + 1, W, 40], bottom = false);
        translate([GX0, 2, 39]) cbox([GX1 - GX0 + PST, W - 4, H - 39]);
        translate([MX, 6, 0]) cbox([CX + CD - MX, W - 12, H - 4], bottom = false);
        translate([CX, 8, 0]) cbox([FL + CD, W - 16, mf(1.75)], bottom = false);
    }
}

figure() model();
