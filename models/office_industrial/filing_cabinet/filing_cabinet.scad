include <../../../lib/figure.scad>
// @name: Filing Cabinet

// Four-drawer vertical filing cabinet, front at y = 0.
W = 15;  D = 28;  H = 52;
BASE = 2.5;                 // recessed kick base
N = 4;
DH = (H - BASE - 1) / N;    // drawer pitch
G  = mg(0.8);  GD = 0.8;
HD = mf(1.2);               // pull standoff

// Horizontal V-groove across the front (45° faces, no bridging).
module hgroove(z) {
    s = max(G, GD) * sqrt(2);
    translate([-1, 0, z]) rotate([0, 90, 0]) rotate([0, 0, 45])
        translate([-s/2, -s/2, 0]) cube([s, s, W + 2]);
}

// Pull whose underside slopes at 45° back to the drawer face.
module pull(z) hull() {
    translate([W/2 - 3, -HD, z]) cbox([6, HD + 0.5, mf(1)]);
    translate([W/2 - 3, -0.01, z - HD]) cube([6, 0.5, mf(1) + HD]);
}

module model() {
    if (DETAILED) {
        difference() {
            cbox([W, D, H]);
            // kick base recess, 45° top edge
            hull() {
                translate([-1, -1, -1]) cube([W + 2, 2, BASE + 1]);
                translate([-1, -1, -1]) cube([W + 2, 1.01, BASE + 2]);
            }
            for (i = [1 : N - 1]) hgroove(BASE + i * DH);
            hgroove(BASE + 0.4);
            // label holder recesses
            for (i = [0 : N - 1]) translate([W/2 - 2, -1, BASE + i * DH + DH - 4.5])
                cube([4, 1 + 0.5, 1.8]);
        }
        for (i = [0 : N - 1]) pull(BASE + i * DH + DH - 7.5);
    } else {
        cbox([W, D, H]);
    }
}

figure() model();
