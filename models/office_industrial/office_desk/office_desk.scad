include <../../../lib/figure.scad>
// @name: Office Desk

// Single-pedestal office desk, front (user side) at y = 0.
// Printed upside down (desk top on the bed) so the top never bridges the
// knee space; previews render it upright.
W = 60;  D = 30;  H = 29;
T  = mf(1.5);          // top thickness
PW = 16;               // pedestal width
PL = mf(1.75);         // panel leg thickness
MP = mf(1);            // modesty panel thickness
G  = mg(0.8);          // drawer groove width
GD = 0.8;              // groove depth
HD = mf(1);            // pull standoff

module upside_down(d, h) {
    if (PREVIEW) children();
    else translate([0, d, h]) rotate([180, 0, 0]) children();
}

// Horizontal groove across the pedestal front at height z.
module hgroove(x0, x1, z) translate([x0 - 1, -1, z - G/2]) cube([x1 - x0 + 2, GD + 1, G]);

module pull(xc, z, w) translate([xc - w/2, 1 - HD, z]) cbox([w, HD + 0.5, mf(1)]);

module model() upside_down(D, H) {
    // top
    translate([0, 0, H - T]) cbox([W, D, T]);
    // drawer pedestal (right)
    px = W - PW - 0.5;
    translate([px, 1, 0]) difference() {
        cbox([PW, D - 2, H - T + 0.5], bottom = false);
        if (DETAILED) {
            // recessed toe kick
            translate([-1, -1, -1]) cube([PW + 2, 2, 4]);
            for (z = [15, 22]) hgroove(0, PW, z);
        }
    }
    if (DETAILED) for (z = [24.5, 18.5, 11]) pull(px + PW/2, z, 6);
    // panel leg (left)
    translate([1, 1, 0]) cbox([PL, D - 2, H - T + 0.5], bottom = false);
    // modesty panel between leg and pedestal
    translate([1, D - 5, 10]) cbox([px - 0.5, MP, H - T - 10 + 0.5]);
}

figure() model();
