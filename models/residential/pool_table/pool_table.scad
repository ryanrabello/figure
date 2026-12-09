include <../../../lib/figure.scad>
// @name: Pool Table (8 ft)

// Generic 8 ft pool table, real-world inches. x = length (100), y = width
// (56), z = height (31 to the rail tops). Playfield 88 x 44.
W = 100;  D = 56;  H = 31;
PW = 88;  PD = 44;                   // playfield (felt) inside the cushions
RX = (W - PW) / 2;  RY = (D - PD) / 2;   // rail widths (6)
TOP_Z = 24;                          // bottom of the rail/slate box
SKIRT = 12;                          // 45° apron rise below the box
BW = W - 2 * SKIRT;  BD = D - 2 * SKIRT; // base footprint (76 x 32)
FELT = DETAILED ? 2 : min(4, max(2, mm2in(0.4)));   // felt below rail top
LEG = 10;                            // corner leg blocks

module base() {
    // 45° apron: from the base footprint up to the full table footprint.
    hull() {
        translate([SKIRT, SKIRT, TOP_Z - SKIRT]) cube([BW, BD, 0.01]);
        translate([0, 0, TOP_Z]) cube([W, D, 0.01]);
    }
    if (DETAILED) {
        // Panel body between four proud corner legs, on a plinth foot.
        translate([SKIRT, SKIRT, 0]) cbox([BW, BD, TOP_Z - SKIRT + 2], bottom = false);
        for (x = [SKIRT - 1, W - SKIRT - LEG + 1], y = [SKIRT - 1, D - SKIRT - LEG + 1])
            translate([x, y, 0]) cbox([LEG, LEG, TOP_Z - SKIRT + 0.5], c = 1);
        translate([SKIRT - 2, SKIRT - 2, 0]) cbox([BW + 4, BD + 4, 2.5], bottom = false);
    } else {
        translate([SKIRT, SKIRT, 0]) cbox([BW, BD, TOP_Z - SKIRT + 2], bottom = false);
    }
}

// Pocket centres: 4 corners and 2 side pockets on the long rails.
POCKETS = [for (x = [RX - 0.6, W / 2, W - RX + 0.6], y = [RY - 0.6, D - RY + 0.6])
           [x, x == W / 2 ? (y < D / 2 ? RY - 1.2 : D - RY + 1.2) : y]];

module model() {
    base();
    difference() {
        translate([0, 0, TOP_Z - 0.5]) cbox([W, D, H - TOP_Z + 0.5], c = DETAILED ? 1.2 : undef);
        // Felt recess; its sides lean out at 45° like cushion noses.
        hull() {
            translate([RX, RY, H - FELT]) cube([PW, PD, 0.01]);
            translate([RX - FELT, RY - FELT, H + 0.01]) cube([PW + 2 * FELT, PD + 2 * FELT, 0.01]);
        }
        if (DETAILED) {
            // Pocket recesses.
            for (p = POCKETS) translate([p[0], p[1], H - 4]) cylinder(h = 5, d = 6);
            // Rail sights (small dimples), 3 per rail section.
            for (i = [1 : 3], s = [0, 1]) {
                translate([RX + i * PW / 8, s ? D - 2 : 2, H - 0.6]) cylinder(h = 1, d = mg(1));
                translate([RX + PW / 2 + i * PW / 8, s ? D - 2 : 2, H - 0.6]) cylinder(h = 1, d = mg(1));
                translate([s ? W - 2 : 2, RY + i * PD / 4, H - 0.6]) cylinder(h = 1, d = mg(1));
            }
            // Groove where the cushion meets the rail top.
            difference() {
                translate([RX - FELT - mg(0.8), RY - FELT - mg(0.8), H - 0.6]) cube([PW + 2 * FELT + 2 * mg(0.8), PD + 2 * FELT + 2 * mg(0.8), 1]);
                translate([RX - FELT, RY - FELT, H - 1]) cube([PW + 2 * FELT, PD + 2 * FELT, 2]);
            }
        }
    }
}

figure() model();
