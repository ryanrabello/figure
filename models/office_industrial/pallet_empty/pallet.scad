// Shared GMA stringer pallet for the pallet_* models. Included after
// lib/figure.scad; defines modules only (no figure() call).
//
// PALLET_W (x) by PALLET_D (y), PALLET_H tall, real inches. Three stringers
// run along y; the fork pockets between them open on the two 40 in faces
// (y = 0 and y = PALLET_D). The bottom deck is one solid slab so the pallet
// prints flat on the bed; the pocket ceilings are short bridges across x.
// Loads sit on top at z = PALLET_H and must stay inside the footprint.

PAL_TB = mf(1);        // bottom deck (solid slab)
PAL_TT = mf(2);        // top deck
PAL_SW = mf(2);        // stringer width
PAL_BOARDS = 7;        // top deck boards (run along x)
PAL_GW = mg(0.9);      // groove between top boards
PAL_GD = 0.7;          // groove depth
PAL_BB = 5;            // bottom deck boards (show on the long faces)

// Fork pocket x ranges, between the stringers.
function pal_pockets() = [
    [PAL_SW, PALLET_W / 2 - PAL_SW / 2],
    [PALLET_W / 2 + PAL_SW / 2, PALLET_W - PAL_SW]];

module pallet() {
    if (DETAILED) {
        difference() {
            cbox([PALLET_W, PALLET_D, PALLET_H], bottom = false);
            // fork pockets, through along y
            for (p = pal_pockets())
                translate([p[0], -1, PAL_TB]) cube([p[1] - p[0], PALLET_D + 2, PALLET_H - PAL_TB - PAL_TT]);
            // gaps between the top deck boards
            for (i = [1 : PAL_BOARDS - 1])
                translate([-1, i * PALLET_D / PAL_BOARDS - PAL_GW / 2, PALLET_H - PAL_GD])
                    cube([PALLET_W + 2, PAL_GW, PAL_GD + 1]);
            // gaps between the bottom deck boards, notched into the long faces
            for (i = [1 : PAL_BB - 1], x = [-1, PALLET_W - 0.8])
                translate([x, i * PALLET_D / PAL_BB - 1, -1]) cube([1.8, 2, PAL_TB + 1]);
        }
    } else {
        // abstract: a block with shallow fork-pocket recesses
        ph = mg(2);
        pz = (PALLET_H - ph) / 2;
        difference() {
            cbox([PALLET_W, PALLET_D, PALLET_H], bottom = false);
            for (p = pal_pockets(), y = [-1, PALLET_D - mg(1)])
                translate([p[0], y, pz]) cube([p[1] - p[0], mg(1) + 1, ph]);
        }
    }
}

// Place a load on the pallet deck (slight overlap so it unions).
module on_pallet() translate([0, 0, PALLET_H - 0.01]) children();
