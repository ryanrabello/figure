include <../../../lib/figure.scad>
// @name: Sandbag Wall

// Straight sandbag wall, 96 long x 24 deep x 36 high: six courses of
// pillow-shaped bags, two bags deep, in a running bond (odd courses start
// and end with a half bag). Each bag has rounded ends in plan and a
// 45° underside, so the wall prints without supports.
L = 96;  D = 24;  H = 36;
N  = 6;              // courses
BH = 9;              // bag height (bags nest into the course below)
CP = (H - BH) / (N - 1);   // course pitch
BL = 24;             // full bag length
BD = D / 2 + 0.6;    // bag depth (two deep, overlapping in the middle)

// Pillow: rounded-rectangle outline (len x dep), 45° lower flank, rounded
// upper flank. Origin at the bag's min corner.
module bag(len, dep, h) {
    r = min(dep / 2, 3.2);   // plan corner radius
    module slab(inset, z, t) translate([0, 0, z]) linear_extrude(t)
        hull() for (x = [r, len - r], y = [r, dep - r]) translate([x, y])
            circle(r = max(r - inset, 0.2), $fn = DETAILED ? 24 : 12);
    hull() {
        slab(h * 0.35, 0, 0.01);             // bottom (inset = rise: 45°)
        slab(0, h * 0.35, h * 0.25);         // belly
        slab(h * 0.18, h * 0.82, 0.01);
        slab(h * 0.45, h - 0.01, 0.01);      // top
    }
}

module model() {
    if (DETAILED) {
        for (c = [0 : N - 1]) for (row = [0, 1]) {
            z = c * CP;
            y = row ? D - BD : 0;
            odd = (c + row) % 2 == 1;
            // [start, length] of each bag in this course row
            bags = odd
                ? concat([[0, BL / 2 + 0.6]],
                         [for (i = [0 : L / BL - 2]) [BL / 2 + i * BL - 0.6, BL + 1.2]],
                         [[L - BL / 2 - 0.6, BL / 2 + 0.6]])
                : [for (i = [0 : L / BL - 1]) [i * BL - (i ? 0.6 : 0), BL + (i ? 0.6 : 0) + (i < L / BL - 1 ? 0.6 : 0)]];
            for (b = bags) translate([b[0], y, z]) bag(b[1], BD, BH);
        }
    } else {
        // massing: battered block with course lines omitted
        hull() {
            translate([0, 1, 0]) cbox([L, D - 2, 1]);
            translate([0, 0, 3]) cbox([L, D, H - 6]);
            translate([0, 2, H - 1]) cbox([L, D - 4, 1]);
        }
    }
}

figure() model();
