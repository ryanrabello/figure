include <../../../lib/figure.scad>
// @name: Arcade Cabinet

// Generic upright arcade cabinet (original design, no artwork), real-world
// inches. x = width (26), y = depth (34, front of the control panel at
// y = 0), z = height (72).
W = 26;  D = 34;  H = 72;
SIDE = 2;                    // side panel lip around the screen recess
K = DETAILED ? 0.8 : ch([W, D, H]);   // edge chamfer (inches)

// Side profile (y, z), front at y = 0. Every downward-facing edge is 45° or
// flatter: the control-panel ledge and the marquee hood.
PROFILE = [
    [6, 0], [6, 32],         // front below the ledge (coin door)
    [0, 38], [0, 41],        // ledge underside 45°, ledge front
    [8, 41.5],               // control panel top
    [11, 44],                // screen bezel bottom
    [17, 62],                // screen, leaning back
    [12, 67],                // marquee hood underside, 45°
    [12, 72],                // marquee front
    [D, 72], [D, 0]];

// Profile extruded across the width, every edge chamfered (45°).
module body() {
    if (K > 0) minkowski() {
        translate([K, 0, 0]) rotate([90, 0, 90]) linear_extrude(W - 2 * K)
            offset(delta = -K) polygon(PROFILE);
        // Octahedron of radius K.
        polyhedron([[K,0,0],[-K,0,0],[0,K,0],[0,-K,0],[0,0,K],[0,0,-K]],
                   [[0,2,4],[2,1,4],[1,3,4],[3,0,4],[2,0,5],[1,2,5],[3,1,5],[0,3,5]]);
    }
    else rotate([90, 0, 90]) linear_extrude(W) polygon(PROFILE);
}

// Screen recess: 1.5 deep into the leaning face, between the side lips.
// Its top wall slopes 45° so it needs no support.
module screen_cut() {
    t = 1.5;
    d = [6, 18] / norm([6, 18]);  n = [d[1], -d[0]];   // along / into face
    b0 = [11, 44] + d * 1.2;  b1 = b0 + n * t;
    top = [17, 62] - d * 1.2;
    // Inner top: where the 45° wall from 'top' meets the inner face line.
    s = ((top[0] + top[1]) - (b1[0] + b1[1])) / (d[0] + d[1]);
    i1 = b1 + d * s;
    translate([SIDE, 0, 0]) rotate([90, 0, 90]) linear_extrude(W - 2 * SIDE)
        polygon([b0 - n * 2, b0, b1, i1, top, top + [-1, 0.5]]);
}

module joystick(x) {
    translate([x, 4, 41]) {
        ccyl(h = 1.2, d = 3);                       // base plate
        cylinder(h = 3, d = mf(0.8));               // shaft
        translate([0, 0, 3]) ccyl(h = 1.6, d = mf(1.8), c = 0.4);   // ball top
    }
}
module buttons(x0) {
    for (i = [0 : 2]) translate([x0 + i * 2.6, 3.4 + (i == 1 ? -0.8 : 0), 41]) ccyl(h = 1.3, d = mf(1.8), c = 0.3);
}

module model() {
    difference() {
        body();
        if (DETAILED) {
            screen_cut();
            // Marquee panel (blank light box), shallow recess.
            translate([SIDE, 11, 67.5]) cube([W - 2 * SIDE, 1.6, 3.5]);
            // Coin door: rectangle groove outline plus two coin slots.
            g = mg(0.9);
            translate([W / 2 - 5, 6, 0]) difference() {
                translate([0, -1, 14]) cube([10, 1.6, 14]);
                translate([g, -2, 14 + g]) cube([10 - 2 * g, 4, 14 - 2 * g]);
            }
            for (x = [W / 2 - 2.2, W / 2 + 2.2 - g]) translate([x, 5, 22]) cube([g, 1.6, 3]);
            // Kick plate groove.
            translate([-1, 5.4, 4]) cube([W + 2, 1, g]);
        }
    }
    if (DETAILED) {
        // Screen glass: a raised panel inside the recess (bezel border shows).
        d = [6, 18] / norm([6, 18]);  n = [d[1], -d[0]];
        p0 = [11, 44] + d * 3 + n * 1.5;  p1 = [17, 62] - d * 3.2 + n * 1.5;
        translate([SIDE + 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(W - 2 * SIDE - 4)
            polygon([p0, p1, p1 - n * 0.6, p0 - n * 0.6 + [0, -0.2]]);
        // Controls for two players.
        joystick(6);       buttons(9);
        joystick(W / 2 + 3); buttons(W / 2 + 6);
    }
}

figure() model();
