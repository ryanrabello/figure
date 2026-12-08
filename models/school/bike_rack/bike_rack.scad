include <../../../lib/figure.scad>
// @name: Wave Bike Rack
// @scales: 50 100

// Wave-style bike rack, about 100 x 24 x 36 in, on a thin base plate. One
// round tube bent into four loops; the loops' crowns are 45° peaks
// (rounded on top) so the tube never overhangs more than 45°, and the
// troughs between loops run along the plate. Length along x.
L = 100;  H = 36;
TD = max(2, mf(1));       // tube diameter
LOOPS = 4;
LW = 14;                  // loop width (leg centre to leg centre)
GAP = 10;                 // trough length between loops
PLATE = [L + 8, 24, mf(1)];

function loop_x(i) = (L - (LOOPS * LW + (LOOPS - 1) * GAP)) / 2 + i * (LW + GAP);

module seg(a, b) hull() { translate(a) sphere(d = TD, $fn = 16); translate(b) sphere(d = TD, $fn = 16); }

module model() {
    pz = PLATE[2];
    translate([-4, -PLATE[1] / 2, 0]) cbox(PLATE, c = 0.6);
    r = TD / 2;
    zl = pz + 0.2;            // tube centre on the plate: half buried
    for (i = [0 : LOOPS - 1]) {
        x0 = loop_x(i);  x1 = x0 + LW;  xm = x0 + LW / 2;
        zp = H - r;                    // peak centre
        zs = zp - LW / 2;              // top of the straight legs
        seg([x0, 0, zl], [x0, 0, zs]);
        seg([x1, 0, zl], [x1, 0, zs]);
        seg([x0, 0, zs], [xm, 0, zp]);
        seg([xm, 0, zp], [x1, 0, zs]);
        // Trough along the plate to the next loop (and short end feet).
        if (i < LOOPS - 1) seg([x1, 0, zl], [x1 + GAP, 0, zl]);
    }
    seg([loop_x(0) - 6, 0, zl], [loop_x(0), 0, zl]);
    seg([loop_x(LOOPS - 1) + LW, 0, zl], [loop_x(LOOPS - 1) + LW + 6, 0, zl]);
    // Surface-mount flanges at the troughs.
    if (DETAILED) for (x = [loop_x(0) - 6, for (i = [0 : LOOPS - 2]) loop_x(i) + LW + GAP / 2, loop_x(LOOPS - 1) + LW + 6])
        translate([x - 3, -3, pz - 0.3]) cbox([6, 6, mf(0.6) + 0.3], c = 0.4);
}

figure() model();
