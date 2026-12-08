include <../../../lib/figure.scad>
// @name: Bunk Bed (Twin over Twin)

// Twin over twin bunk bed printed as one piece. Solid head and foot panels
// carry the upper deck, which bridges between them; 45° brackets under the
// deck shorten the bridge. Guard rails on the upper bunk and a ladder at the
// foot end of the open side (+x).
MAT_W = 38;  MAT_L = 75;  MAT_H = 6;
RIM   = 1;
END_T = mf(2.5);                     // head and foot panels
W = MAT_W + 2 * RIM;                 // 40
L = MAT_L + 2 * RIM + 2 * END_T;     // 82
PLAT_H = 8;                          // lower platform
DECK_Z = 42;  DECK_T = mf(2.5);      // upper deck
UTOP   = DECK_Z + DECK_T + MAT_H;    // upper mattress top
RAIL_T = mf(1.5);  RAIL_H = 5;       // guard rails above the upper mattress
END_H  = 64;
BR = 4;                              // 45° deck brackets
LAD_Y = END_T + 2;  LAD_W = 14;      // ladder position / width (y)
LAD_T = 2.5;                         // ladder depth (x, outside the frame)

// Mattress with pillow and duvet in the bed_queen style; z0 = mattress base.
module bunk(z0) {
    translate([RIM, END_T + RIM, z0 - 0.5])
        cbox([MAT_W, MAT_L, MAT_H + 0.5], c = DETAILED ? 1.5 : undef);
    if (DETAILED) {
        top = z0 + MAT_H;
        translate([RIM + 6, L - END_T - 20, top - 0.5]) cbox([MAT_W - 12, 18, 5], c = 2);
        dl = MAT_L - 24;
        translate([RIM - 0.5, END_T + RIM - 0.5, z0])
            cbox([MAT_W + 1, dl, MAT_H + 1.5], c = 1.5, bottom = false);
        translate([RIM - 0.5, END_T + RIM - 0.5 + dl - 12, top + 1])
            cbox([MAT_W + 1, 12, 1.8], c = 0.8);
    }
}

module model() {
    difference() {
        union() {
            // End panels.
            for (y = [0, L - END_T]) translate([0, y, 0]) cbox([W, END_T, END_H]);
            // Lower platform and bunk.
            translate([0, END_T - 0.5, 0]) cbox([W, L - 2 * END_T + 1, PLAT_H]);
            bunk(PLAT_H);
            // Upper deck with 45° brackets at both ends.
            translate([0, END_T - 0.5, DECK_Z]) cbox([W, L - 2 * END_T + 1, DECK_T]);
            for (s = [0, 1])
                translate([0, s ? L - END_T + 0.01 : END_T - 0.01, 0]) mirror([0, s, 0])
                    rotate([90, 0, 90]) linear_extrude(W)
                        polygon([[0, DECK_Z + 0.01], [BR, DECK_Z + 0.01], [0, DECK_Z - BR]]);
            bunk(DECK_Z + DECK_T);
            // Guard rails: full length at the back, open at the ladder in front.
            zr = DECK_Z + DECK_T - 0.5;
            rh = UTOP + RAIL_H - zr;
            translate([0, END_T - 0.5, zr]) cbox([RAIL_T, L - 2 * END_T + 1, rh]);
            translate([W - RAIL_T, LAD_Y + LAD_W, zr]) cbox([RAIL_T, L - END_T + 0.5 - LAD_Y - LAD_W, rh]);
            // Ladder (1:50 only): two stiles and rungs, outside the open side.
            if (DETAILED) {
                st = mf(1.6);
                for (y = [LAD_Y, LAD_Y + LAD_W - st])
                    translate([W - 0.5, y, 0]) cbox([LAD_T + 0.5, st, UTOP]);
                for (z = [PLAT_H + 8 : 10 : DECK_Z - 2])
                    translate([W, LAD_Y, z]) cbox([LAD_T, LAD_W, mf(1.6)]);
            }
        }
        bed_label("TWIN", "T", W, L);
    }
}

figure() model();
