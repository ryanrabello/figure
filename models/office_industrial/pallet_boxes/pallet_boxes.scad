include <../../../lib/figure.scad>
// @name: Pallet of Boxes
// @scales: 50 100

// Pallet stacked with cardboard cartons in a brick pattern: every other
// layer is offset by half a carton both ways. Cartons are chamfered boxes
// that touch, so each seam is a 45° V-groove (prints without supports).
include <../pallet_empty/pallet.scad>

M  = 0.5;                       // load inset from the pallet edge
LW = PALLET_W - 2 * M;          // load footprint
LD = PALLET_D - 2 * M;
NX = 2;  NY = 3;                // cartons per layer
CW = LW / NX;  CD = LD / NY;    // carton footprint
CH = 8.5;                       // carton height
NL = 4;                         // layers (5.5 + 4 x 8.5 = 39.5 <= 40)

// Cut positions along a run of n cartons of size s, optionally offset half.
function cuts(n, s, half) =
    half ? concat([0], [for (i = [0 : n - 1]) s / 2 + i * s], [n * s])
         : [for (i = [0 : n]) i * s];

module layer(half) {
    xs = cuts(NX, CW, half);
    ys = cuts(NY, CD, half);
    for (i = [0 : len(xs) - 2], j = [0 : len(ys) - 2])
        translate([xs[i], ys[j], 0])
            cbox([xs[i + 1] - xs[i], ys[j + 1] - ys[j], CH]);
}

module model() {
    pallet();
    on_pallet() translate([M, M, 0])
        for (l = [0 : NL - 1]) translate([0, 0, l * CH]) layer(l % 2 == 1);
}

figure() model();
