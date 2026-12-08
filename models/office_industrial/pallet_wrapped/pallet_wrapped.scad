include <../../../lib/figure.scad>
// @name: Stretch-Wrapped Pallet
// @scales: 50 100

// Pallet load under stretch film: a block with rounded vertical corners and
// a softened top, wrapped in overlapping horizontal bands. Each band stands
// proud of the block with 45° bevels top and bottom, so it prints without
// supports.
include <../pallet_empty/pallet.scad>

WT = max(0.7, mm2in(0.3));      // band thickness (proud of the block)
M  = 0.5 + WT;                  // block inset, so bands stay on the pallet
LW = PALLET_W - 2 * M;
LD = PALLET_D - 2 * M;
LH = 33;                        // load height (5.5 + 33 = 38.5 <= 40)
R  = 3;                         // corner radius
TOP = 1.5;                      // height of the softened top
// bands: [z bottom, height]
BANDS = [[0, 6.5], [5.5, 6], [12, 5], [16.5, 6.5], [23, 5.5], [27.5, 5]];

module rounded_block(w, d, h, r, c = undef) {
    hull() for (x = [r, w - r], y = [r, d - r])
        translate([x, y, 0]) ccyl(h = h, r = r, c = c);
}

module model() {
    pallet();
    on_pallet() translate([M, M, 0]) {
        // wrapped goods: rounded block with a slightly domed top
        hull() {
            rounded_block(LW, LD, LH - TOP, R);
            translate([TOP, TOP, 0]) rounded_block(LW - 2 * TOP, LD - 2 * TOP, LH, R);
        }
        // film bands
        for (b = BANDS)
            translate([-WT, -WT, b[0]])
                rounded_block(LW + 2 * WT, LD + 2 * WT, b[1], R + WT, c = WT + 0.2);
    }
}

figure() model();
