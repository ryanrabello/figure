include <../../../lib/figure.scad>
// @name: Wine Rack (Diamond)

// Wall-hung diamond-lattice wine rack, about 37 W x 12 D x 48 H: a frame
// with a back panel and 45° crossing lattice members forming diamond bins.
// Most bins hold a stack of bottles, shown as bottle ends with punted round
// recesses. Printed on its back (lattice face up), so the 45° members and
// bottles need no support. Real-world inches.
P = 11;                     // lattice pitch (diamond width and height)
NX = 3;  NZ = 4;            // interior is NX*P x NZ*P
F = 1.75;                   // frame thickness
D = 12;
BACK = mf(0.6);
TM = mf(1.2);               // lattice member thickness
BR = 1.4;                   // bottle end radius
IW = NX * P;  IH = NZ * P;
W = IW + 2 * F;  H = IH + 2 * F;

// Lattice member along x + s*z = c (s = +-1), clipped to the interior.
module member(s, c)
    intersection() {
        translate([F, 0, F]) cube([IW, D, IH]);
        translate([F + c, 0, F]) rotate([0, s > 0 ? 45 : -45, 0])
            translate([-TM / 2, 0, -2 * IH]) cube([TM, D - BACK / 2, 4 * IH]);
    }

// Bottle end: a disc from the back panel to near the front, with a punt.
module bottle_end(x, z)
    translate([F + x, 1.4, F + z]) rotate([-90, 0, 0]) difference() {
        cylinder(h = D - 1.4 - BACK / 2, r = BR, $fn = 24);
        translate([0, 0, -0.01]) cylinder(h = 0.61, r1 = 0.8, r2 = 0.2, $fn = 16);
    }

module model() {
    // Frame and back panel.
    difference() {
        cbox([W, D, H]);
        translate([F, -1, F]) cube([IW, D - BACK + 1, IH]);
    }
    if (DETAILED) {
        // Lattice: lines x + z = k P and x - z = k P (interior coordinates).
        for (k = [-NZ : NX + NZ], s = [-1, 1]) member(s, k * P);
        // Bottles in the diamond bins: centres at x = (k+m+1)P/2, z = (k-m)P/2.
        lim = P / 2 - TM / sqrt(2) - BR * sqrt(2) - 0.05;
        offs = [[0, -lim], [-lim * 0.6, 0], [lim * 0.6, 0], [0, lim]];
        for (k = [-NZ : NX + NZ], m = [-NZ : NX + NZ]) {
            cx = (k + m + 1) * P / 2;  cz = (k - m) * P / 2;
            fill = [4, 3, 4, 0, 2, 4, 3][abs(k * 5 + m * 3) % 7];   // 0: empty bin
            for (j = [0 : 3]) let(x = cx + offs[j][0], z = cz + offs[j][1])
                if (fill > 0 && j < min(fill, 4)
                    && x > BR + 0.2 && x < IW - BR - 0.2 && z > BR + 0.2 && z < IH - BR - 0.2)
                    bottle_end(x, z);
        }
    }
}

figure() lay_on_back(D) model();
