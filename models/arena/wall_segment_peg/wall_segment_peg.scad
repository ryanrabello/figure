include <../../../lib/figure.scad>
include <../grid_tile/arena_grid.scad>
// @name: Modular Wall Segment

// Modular 10 ft wall segment, 120 long x 12 thick x 96 tall, with 2 square
// pegs under it that plug into the sockets of grid_tile. Pegs sit on the
// wall's centre line, 30 in from each end: PEG SPACING 60 in centre to
// centre, matching the tile's socket spacing (see arena_grid.scad).
// Peg sizes are printed mm (3.0 / 2.0 / 1.2 mm square at 1:50 / 1:100 /
// 1:200), 0.4 mm smaller than the sockets.
// V-groove panel joints on both faces; the cap line is a groove too.
// Print orientation: lay_on_back, so the wall lies on its back face and
// the pegs point sideways (a 1.2-1.6 mm cantilever), not into the bed.
L = 120;  D = 12;  H = 96;
PW = mm2in(PEG_W_MM);
PL = mm2in(PEG_L_MM);

module vgroove_z(x, y) translate([x, y, H / 2]) rotate(45)
    cube([1.1, 1.1, H + 2], center = true);
module vgroove_x(y, z) translate([L / 2, y, z]) rotate([45, 0, 0])
    cube([L + 2, 1.1, 1.1], center = true);

module model() lay_on_back(D) {
    difference() {
        cbox([L, D, H], bottom = false);
        if (DETAILED) for (y = [0, D]) {
            for (x = [40, 80]) vgroove_z(x, y);
            for (z = [8, 48, H - 6]) vgroove_x(y, z);
        }
    }
    // pegs (below z = 0), chamfered tips
    for (x = [GRID_INSET, L - GRID_INSET]) translate([x - PW / 2, D / 2 - PW / 2, -PL])
        cbox([PW, PW, PL + 0.5], c = mm2in(0.2));
}

figure() model();
