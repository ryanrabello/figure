include <../../../lib/figure.scad>
// @name: Kids' Cubbies

// 48 x 15 x 48 kids' cubby unit: 4 columns x 3 rows of open cubbies on a
// toe-kick base, with tote bins in a few of them at 1:50. Front at y = 0.
// Printed lying on its back (lay_on_back): the cubbies open upward.
W = 48;  D = 15;  H = 48;
P = mf(0.75);               // panel thickness
KICK = 3;                   // toe kick height
COLS = 4;  ROWS = 3;
CW = (W - (COLS + 1) * P) / COLS;          // cubby clear width
CH = (H - KICK - (ROWS + 1) * P) / ROWS;   // cubby clear height
BINS = [[0, 0], [2, 0], [1, 1], [3, 2]];   // [col, row] cubbies with bins

function cx(i) = P + i * (CW + P);
function cz(j) = KICK + P + j * (CH + P);

module model() lay_on_back(D) {
    pd = DETAILED ? D - P : min(8, D - P);   // cubby depth
    difference() {
        cbox([W, D, H], c = DETAILED ? 0.6 : undef);
        for (i = [0 : COLS - 1], j = [0 : ROWS - 1])
            translate([cx(i), -1, cz(j)]) cube([CW, pd + 1, CH]);
        // Toe kick recess.
        if (DETAILED) translate([P, -1, -1]) cube([W - 2 * P, 1.5 + 1, KICK + 1]);
    }
    if (DETAILED) for (b = BINS) {
        g = mg(0.5);
        bw = CW - 2 * g;  bh = CH * 0.7;  bd = pd - 1.5;
        translate([cx(b[0]) + g, D - P - bd - 0.01, cz(b[1]) - 0.01])
        difference() {
            cbox([bw, bd + 0.02, bh], bottom = false);
            // Hand hole in the bin front.
            translate([bw / 2 - 2, -1, bh - 3]) cube([4, 1 + mm2in(0.5), 1.5]);
        }
    }
}

figure() model();
