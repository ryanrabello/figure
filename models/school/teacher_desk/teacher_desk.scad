include <../../../lib/figure.scad>
// @name: Teacher's Desk

// 60 x 30 x 30 double-pedestal teacher's desk, front (teacher side) at
// y = 0. Left pedestal: three box drawers; right pedestal: a box drawer
// over a file drawer; a pencil drawer across the knee space and a modesty
// panel at the back.
// Printed upside down (top on the bed) like the office desk, so the top
// never bridges the knee space; previews render it upright.
W = 60;  D = 30;  H = 30;
T  = mf(1.5);          // top thickness
PW = 15;               // pedestal width
PIN = 0.75;            // pedestal inset from the top's sides
FY = 1;                // pedestal front set back from the top's edge
G  = mg(0.8);          // drawer groove width
GD = 0.8;              // groove depth
KICK = 3.5;            // toe kick height
MP = mf(1);            // modesty panel thickness

module upside_down(d, h) {
    if (PREVIEW) children();
    else translate([0, d, h]) rotate([180, 0, 0]) children();
}

// Horizontal groove across a front face (plane y = yf) at height z.
module hgroove(x0, x1, z, yf) translate([x0 - 1, yf - 1, z - G / 2]) cube([x1 - x0 + 2, GD + 1, G]);
// Vertical groove at x.
module vgroove(x, z0, z1, yf) translate([x - G / 2, yf - 1, z0]) cube([G, GD + 1, z1 - z0]);

// Bar pull on a front face at y = yf, protruding toward -y. Flat underside
// (it faces up when printed upside down) and a 45° bevel on top.
module pull(xc, z, w, yf) {
    d = mf(1);  hh = mf(1);
    translate([xc - w / 2, yf, z]) rotate([90, 0, 90]) linear_extrude(w)
        polygon([[0.3, 0], [-d, 0], [-d, hh], [0.3, hh + d + 0.3]]);
}

module pedestal(x0, drawers) {
    zt = H - T;
    difference() {
        translate([x0, FY, 0]) cbox([PW, D - FY - 1, zt + 0.5], bottom = false);
        if (DETAILED) {
            // Toe kick recess.
            translate([x0 - 1, FY - 1, -1]) cube([PW + 2, 2.5, KICK + 1]);
            // Drawer seams (drawers = list of bottom heights above the kick).
            for (z = drawers) hgroove(x0, x0 + PW, z, FY);
            hgroove(x0, x0 + PW, KICK + 0.5, FY + 1.5);
        }
    }
    if (DETAILED) {
        zs = concat(drawers, [zt]);
        for (i = [0 : len(drawers) - 1])
            pull(x0 + PW / 2, (zs[i] + zs[i + 1]) / 2 - 0.5, 5, FY);
    }
}

module model() upside_down(D, H) {
    zt = H - T;
    // Top.
    translate([0, 0, zt]) cbox([W, D, T]);
    // Pedestals: left with three drawers, right with a box drawer over a file.
    pedestal(PIN, [KICK + 2.5, 12, 19.5]);
    pedestal(W - PIN - PW, [KICK + 2.5, 17.5]);
    // Pencil drawer across the knee space.
    kx = PIN + PW - 0.5;  kw = W - 2 * (PIN + PW) + 1;
    difference() {
        translate([kx, FY + 1, zt - 3.5]) cbox([kw, D - FY - 4, 4]);
        if (DETAILED) {
            vgroove(kx + 0.5 + G / 2, zt - 4, zt, FY + 1);
            vgroove(kx + kw - 0.5 - G / 2, zt - 4, zt, FY + 1);
        }
    }
    if (DETAILED) pull(W / 2, zt - 2.5, 8, FY + 1);
    // Modesty panel at the back.
    translate([kx, D - 2.5 - MP, 8]) cbox([kw, MP, zt - 8 + 0.5]);
}

figure() model();
