include <../../../lib/figure.scad>
include <arena_grid.scad>
// @name: Grid Floor Tile

// Modular 10 x 10 ft arena floor tile: a slab with a 2 ft grid of shallow
// V-grooves (1:50) and 4 square SOCKET through-holes on the centre lines,
// 30 in from each edge. Socket spacing along a centre line is 60 in, the
// same as the peg spacing of wall_segment_peg, so a wall clicks in along
// either centre line. Sockets are 0.4 mm larger than the pegs (FIT_CLEARANCE
// per side); sizes are in printed mm, see arena_grid.scad:
//   1:50  peg 3.0 mm, socket 3.4 mm, tile 2.0 mm thick
//   1:100 peg 2.0 mm, socket 2.4 mm, tile 2.0 mm thick
//   1:200 peg 1.2 mm, socket 1.6 mm, tile 1.6 mm thick
S  = GRID_TILE;
T  = mm2in(TILE_T_MM);
SW = mm2in(SOCKET_W_MM);
SOCKETS = [[GRID_INSET, S / 2], [S - GRID_INSET, S / 2],
           [S / 2, GRID_INSET], [S / 2, S - GRID_INSET]];

module model() {
    difference() {
        cbox([S, S, T]);
        for (p = SOCKETS) translate([p[0], p[1], 0]) {
            translate([-SW / 2, -SW / 2, -1]) cube([SW, SW, T + 2]);
            // small 45° lead-in at the top of the socket
            translate([0, 0, T - mm2in(0.2)]) hull() {
                cube([SW, SW, 0.01], center = true);
                translate([0, 0, mm2in(0.2) + 0.01]) cube([SW + 2 * mm2in(0.2), SW + 2 * mm2in(0.2), 0.02], center = true);
            }
        }
        if (DETAILED) for (i = [1 : S / 24 - 1]) {
            g = mm2in(0.6);   // groove width at the surface (0.3 mm deep)
            translate([i * 24, S / 2, T]) rotate([0, 45, 0]) cube([g / sqrt(2), S + 2, g / sqrt(2)], center = true);
            translate([S / 2, i * 24, T]) rotate([45, 0, 0]) cube([S + 2, g / sqrt(2), g / sqrt(2)], center = true);
        }
    }
}

figure() model();
