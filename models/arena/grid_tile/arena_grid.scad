// Arena grid fit system, shared by grid_tile and wall_segment_peg.
// Include after lib/figure.scad.
//
// A 120 x 120 in grid tile has 4 square SOCKETS (through holes) on its two
// centre lines, 30 in from each edge: (30, 60), (90, 60), (60, 30), (60, 90).
// A 120 in wall segment has 2 square PEGS under it, 30 in from each end, so
// the PEG SPACING is 60 in centre to centre (30.48 mm at 1:50, 15.24 mm at
// 1:100, 7.62 mm at 1:200). A wall plugs in along either centre line.
//
// Peg and socket sizes are in PRINTED mm (not scaled), so the fit is the
// same at every scale: socket = peg + 2 * FIT_CLEARANCE (0.4 mm larger).
GRID_TILE    = 120;    // in, tile side
GRID_INSET   = 30;     // in, socket / peg distance from the tile / wall end
GRID_SPACING = 60;     // in, peg / socket spacing (centre to centre)

// The peg must fit under a 12 in wall: 1.52 mm thick at 1:200.
PEG_W_MM    = SCALE >= 150 ? 1.2 : SCALE >= 75 ? 2.0 : 3.0;   // square peg side
PEG_L_MM    = SCALE >= 150 ? 1.2 : 1.6;                       // peg length
SOCKET_W_MM = PEG_W_MM + 2 * FIT_CLEARANCE;                   // square hole side
TILE_T_MM   = PEG_L_MM + 0.4;                                 // tile thickness
