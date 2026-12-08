include <../../../lib/figure.scad>
// @name: Conference Table

// Racetrack (boat-ended) conference table seating 8.
// The underside is a 45° taper from the top edge down to the pedestals, so
// it prints with no supports; the flat soffit between the two pedestals is a
// bridge.
L  = 120;   // length (x)
W  = 48;    // width (y)
H  = 30;    // height
T  = 3;     // visible top edge band
TAPER = 16; // inward offset of the taper = its height (45°)

R  = W / 2;           // end radius
S  = L - W;           // straight length between end centres
Z0 = H - T - TAPER;   // bottom of the taper (soffit)

// Racetrack prism of radius r, height h, at z.
module track(r, h, z = 0) {
    translate([0, 0, z])
    hull() for (sx = [-S/2, S/2]) translate([sx, 0, 0]) cylinder(h = h, r = r);
}

module top() {
    k = ch([W, W, T]);
    hull() {
        track(R, T - k, Z0 + TAPER);        // vertical edge band
        track(R - k, T, Z0 + TAPER);        // chamfered top rim
        track(R - TAPER, 0.01, Z0);         // 45° taper down to soffit
    }
}

module pedestal(x) {
    pd = W - 2*TAPER;                       // matches soffit width
    translate([x, 0, 0]) {
        ccyl(h = 1.5, d = pd + 8);          // floor disc
        ccyl(h = Z0 + 0.5, d = pd - 2);     // drum
    }
}

module model() {
    translate([L/2, W/2, 0]) {
        top();
        if (DETAILED) {
            pedestal(-S/2 + 4);
            pedestal( S/2 - 4);
        } else {
            // one long plinth under the whole soffit
            track(R - TAPER - 1, Z0 + 0.5);
        }
    }
}

figure() model();
