include <../../../lib/figure.scad>
// @name: Pallet of Sacks
// @scales: 50 100

// Filled sacks stacked on a pallet, alternating a 2 x 3 layer and a 3 x 2
// layer so the seams cross. Each sack is a pillow: its underside slopes in
// at 45° (prints without supports) and its top is rounded off. Layers nest
// slightly into the one below, as soft sacks do.
include <../pallet_empty/pallet.scad>

M  = 0.5;                       // load inset from the pallet edge
LW = PALLET_W - 2 * M;
LD = PALLET_D - 2 * M;
SH = 6.5;                       // sack height
PITCH = 5.5;                    // layer spacing (layers nest 1 in)
NL = 6;                         // 5 x 5.5 + 6.5 = 34, total 39.5 <= 40
RC = 2.5;                       // corner radius at full size
// pillow profile: [z, inset]. The first step is about 43°; the rest rounds the top.
PROFILE = [[0, 1.4], [1.6, -0.1], [3.6, -0.1], [4.8, 0.35],
           [5.7, 1.0], [SH, 2.2]];

module slice(w, d, i) {
    linear_extrude(0.01)
    translate([RC, RC]) offset(r = RC - i) square([w - 2 * RC, d - 2 * RC]);
}

module sack(w, d) {
    hull() for (p = PROFILE)
        translate([0, 0, min(p[0], SH - 0.01)]) slice(w, d, p[1]);
}

module layer(nx, ny) {
    w = LW / nx; d = LD / ny;
    for (i = [0 : nx - 1], j = [0 : ny - 1])
        translate([i * w, j * d, 0]) sack(w, d);
}

module model() {
    pallet();
    on_pallet() translate([M, M, 0])
        for (l = [0 : NL - 1]) translate([0, 0, l * PITCH])
            if (l % 2 == 0) layer(2, 3); else layer(3, 2);
}

figure() model();
