include <../../../lib/figure.scad>
// @name: Area Rug (8x10)
// @scales: 50

// 8 x 10 ft area rug: a thin slab (0.8 mm printed) with a debossed border
// pattern of two inset grooves and a centre medallion. Grooves are 0.4 mm
// deep and wider than the minimum gap. Real-world inches.

W = 96;  L = 120;
T = mf(0.5);                    // 0.8 mm printed
GD = T / 2;                     // groove depth
G  = mg(1.0) + 0.3;             // groove width

// Rectangular groove ring inset by i.
module ring(i) {
    difference() {
        translate([i, i, T - GD]) cube([W - 2 * i, L - 2 * i, 1]);
        translate([i + G, i + G, T - GD - 1]) cube([W - 2 * (i + G), L - 2 * (i + G), 3]);
    }
}

// Diamond groove outline centred on the rug.
module diamond(a, b) {
    translate([W / 2, L / 2, T - GD]) linear_extrude(1) difference() {
        polygon([[a, 0], [0, b], [-a, 0], [0, -b]]);
        offset(delta = -G * 1.2) polygon([[a, 0], [0, b], [-a, 0], [0, -b]]);
    }
}

module model() {
    difference() {
        cbox([W, L, T], bottom = false);
        if (DETAILED) {
            ring(4);
            ring(10);
            diamond(22, 30);
            diamond(10, 14);
            // Corner squares in the border band.
            for (x = [6.5, W - 6.5 - 3.5], y = [6.5, L - 6.5 - 3.5])
                translate([x - 1, y - 1, T - GD]) cube([3.5 + 2, 3.5 + 2, 1]);
        }
    }
}

figure() model();
