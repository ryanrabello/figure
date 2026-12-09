include <../../../lib/figure.scad>
// @name: Cover Crates

// Stack of three wooden cover crates: two 48 in cubes side by side with a
// 36 in cube on top, offset back and to the right. Each side shows a
// raised frame with an X-brace over V-grooved planks. One solid.
B = 48;   // bottom crates
T = 36;   // top crate
TX = 34; TY = 4;          // top crate position (spans the joint below)
FR = 4;   // frame board width
P  = 0.8; // frame / brace proud

// V-groove along x at height z on the face y = 0 (cut into the face).
module vgroove(len, z) translate([len / 2, 0, z]) rotate([45, 0, 0])
    cube([len, 0.85, 0.85], center = true);

// Detail for the face y = 0 of an s x s crate: frame and X-brace, proud
// toward -y. 45° undersides everywhere (diagonals are exactly 45°).
module face_detail(s) {
    w = FR;
    // frame boards: bottom / top
    for (z = [0, s - w]) hull() {
        translate([0.4, 0, z]) cube([s - 0.8, 0.01, w]);
        translate([0.8, -P, z + (z == 0 ? 0 : P)]) cube([s - 1.6, 0.01, w - (z == 0 ? 0.4 : P + 0.4)]);
    }
    // frame boards: left / right
    for (x = [0, s - w]) hull() {
        translate([x + (x == 0 ? 0.4 : 0), 0, 0.4]) cube([w - 0.4, 0.01, s - 0.8]);
        translate([x + (x == 0 ? 0.8 : 0), -P, 1.2]) cube([w - 0.8, 0.01, s - 2.4]);
    }
    // X-brace (two diagonal boards)
    for (m = [0, 1]) translate([s / 2, 0, s / 2]) mirror([m, 0, 0]) rotate([0, -45, 0])
        hull() {
            translate([-(s - w) * 0.68, 0, -w / 2]) cube([(s - w) * 1.36, 0.01, w]);
            translate([-(s - w) * 0.68, -P, -w / 2 + P]) cube([(s - w) * 1.36, 0.01, w - 2 * P]);
        }
}

// skip: face rotations left plain (1 = +x face, 3 = -x face), for faces
// that touch a neighbouring crate.
module crate(s, skip = []) {
    difference() {
        cbox([s, s, s]);
        if (DETAILED) for (r = [0 : 3]) if (len(search(r, skip)) == 0)
            translate([s / 2, s / 2, 0]) rotate(r * 90) translate([-s / 2, -s / 2, 0])
                for (i = [1 : 5]) vgroove(s, i * s / 6);
    }
    if (DETAILED) for (r = [0 : 3]) if (len(search(r, skip)) == 0)
        translate([s / 2, s / 2, 0]) rotate(r * 90) translate([-s / 2, -s / 2, 0])
            intersection() {
                face_detail(s);
                translate([0, -P - 1, 0]) cube([s, P + 2, s]);
            }
}

module model() {
    crate(B, skip = [1]);
    translate([B, 0, 0]) crate(B, skip = [3]);
    translate([TX, TY, B]) crate(T);
}

figure() model();
