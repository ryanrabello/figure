include <../../../lib/figure.scad>
// @name: IBC Tote

// 275-gallon IBC tote, 40 x 48 x 46: a tank in a tubular cage grid on a
// pallet base, with a fill cap on top and a valve at the front (y = 0).
W = 40;  D = 48;  H = 46;
PB = 6;             // pallet base height
TI = 1.5;           // tank inset inside the cage
TT = H - 2;         // tank top
B  = mf(1.6);       // cage tube section
VP = [5, 15.5, 26, 35, W - 5];          // vertical bars on the x faces
HZ = [PB + 0.5, 17, 27.5, 38, TT];         // horizontal bar heights

// Horizontal bar of length l along x with a 45° underside back to the
// tank face behind it (at y = TI).
module hbar_x(x0, l, z) hull() {
    translate([x0, 0, z]) cbox([l, B, B]);
    translate([x0, TI, z - (TI)]) cube([l, 0.5, B + TI]);
}

module cage_face(len) {
    for (z = HZ) hbar_x(0, len, z);
    for (x = [0 : (len - B) / 5 : len - B + 0.01]) translate([x, 0, PB - 0.5]) cbox([B, B + TI, TT + B - PB + 0.5]);
}

module model() {
    if (DETAILED) {
        // pallet base with two fork tunnels (5 in deck bridges)
        difference() {
            cbox([W, D, PB], bottom = false);
            for (x = [5, 25]) translate([x, -1, -1]) cube([10, D + 2, 4.5]);
        }
        // tank
        translate([TI, TI, PB - 0.5]) cbox([W - 2*TI, D - 2*TI, TT - PB + 0.5], c = 3);
        // cage on the four faces
        cage_face(W);
        translate([W, D, 0]) rotate(180) cage_face(W);
        translate([0, D, 0]) rotate(-90) cage_face(D);
        translate([W, 0, 0]) rotate(90) cage_face(D);
        // top grid: bars across the top
        for (x = [4, W - 4 - B]) translate([x, 0, TT]) cbox([B, D, B]);
        for (y = [8, 18, D - 18 - B, D - 8 - B]) translate([0, y, TT]) cbox([W, B, B]);
        // fill cap and valve
        translate([W/2, D/2, TT - 1]) { ccyl(h = 3.5, d = 8); ccyl(h = 4.5, d = 5); }
        hull() {
            translate([W/2 - 3, -2, PB + 2]) cbox([6, 3 + TI, 3.5]);
            translate([W/2 - 3, TI, PB]) cube([6, 0.5, 5.5]);
        }
    } else {
        cbox([W, D, PB], bottom = false);
        translate([0.5, 0.5, PB - 0.5]) cbox([W - 1, D - 1, H - PB + 0.5]);
    }
}

figure() model();
