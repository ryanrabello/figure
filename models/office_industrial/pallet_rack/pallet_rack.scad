include <../../../lib/figure.scad>
// @name: Pallet Rack

// One bay of selective pallet racking, printed EMPTY: two upright frames,
// a ground deck and three beam levels with solid decks. Pallet loads are
// separate models (pallet_*) that slide into any level.
//
// Fit: every level's clear opening is exactly RACK_OPEN_W x RACK_OPEN_H x
// RACK_OPEN_D (deck top to beam underside, between upright faces, deck
// depth) at every scale; only the frame members grow with mf().
//
// Print orientation: the STL lies on its back (lay_on_back), so the rear
// posts and the rear beams / ground deck edge sit flat on the bed, the decks
// stand up as walls and the end-frame bracing becomes vertical struts and
// diagonals at most 45° from vertical. The front posts bridge about 12 mm
// between brace nodes at 1:50.
OW = RACK_OPEN_W;   // clear width between uprights
OH = RACK_OPEN_H;   // clear height per level
D  = RACK_OPEN_D;   // frame / deck depth (y)

P  = mf(3);         // upright post section (x and y)
BH = mf(4);         // beam height
BD = mf(2);         // beam depth (y)
DK = mf(1.5);       // deck thickness
G  = mf(4);         // ground deck height
N  = 3;             // beam levels above the ground deck

W  = OW + 2 * P;              // outside width
H  = G + N * (OH + BH);       // upright height (top beam flush with posts)

// Deck top of level i (0 = ground deck, N = top beam level).
function deck_top(i) = i == 0 ? G : G + i * (OH + BH);

// End-frame bracing: horizontal struts at NP + 1 nodes, one diagonal per
// panel. Panel height (about 24 in) is below the 36 in strut run, so the
// diagonals stay within 45° of vertical when printed lying on the back,
// and the nodes line up with the beam levels.
BT = mf(1.6);                 // brace section
NP = 6;                       // panels per frame
function node_z(k) = BT / 2 + k * (H - BT) / NP;

module brace_node(y, z, x) translate([x, y, z - BT / 2]) cube([BT, BT, BT]);

module frame(x0) {
    translate([x0, 0, 0]) {
        // posts, sharp at the floor
        for (y = [0, D - P]) translate([0, y, 0]) cbox([P, P, H], bottom = false);
        if (DETAILED) {
            bx = (P - BT) / 2;
            yf = P - BT;          // node cube inside the front post
            yr = D - P;           // node cube inside the rear post
            for (k = [0 : NP]) {  // horizontal struts
                translate([bx, P - 0.1, node_z(k) - BT / 2])
                    cube([BT, D - 2 * P + 0.2, BT]);
            }
            for (k = [0 : NP - 1]) hull() {   // diagonals, alternating
                brace_node(k % 2 == 0 ? yr : yf, node_z(k), bx);
                brace_node(k % 2 == 0 ? yf : yr, node_z(k + 1), bx);
            }
            // foot plates, kept inside y = [0, D] so the back stays flat
            fp = mf(1);
            translate([-0.75, 0, 0]) cbox([P + 1.5, P + 0.75, fp], bottom = false);
            translate([-0.75, D - P - 0.75, 0]) cbox([P + 1.5, P + 0.75, fp], bottom = false);
        } else {
            // abstract: the frame is a solid panel between the posts
            translate([0, P - 0.1, 0]) cbox([P, D - 2 * P + 0.2, H], bottom = false);
        }
    }
}

module level(i) {
    zt = deck_top(i);
    x0 = P - 0.5;             // members run 0.5 into the posts
    L  = OW + 1;
    if (i == 0) {
        translate([x0, 0, 0]) cbox([L, D, G], bottom = false);
    } else {
        // front and back beams
        for (y = [0, D - BD]) translate([x0, y, zt - BH]) cbox([L, BD, BH]);
        // deck between them, flush with the beam tops
        translate([x0, BD - 1, zt - DK]) cube([L, D - 2 * BD + 2, DK]);
        // 45° fillet behind the front beam: lying on the back the beam's
        // rear face would be a flat ledge under the deck
        if (BH > DK) {
            e = BH - DK;
            hull() {
                translate([x0, BD - 0.75, zt - BH]) cube([L, 0.75, e]);
                translate([x0, BD - 0.75, zt - DK - 0.01]) cube([L, 0.75 + e, 0.01]);
            }
        }
    }
}

module model() {
    frame(0);
    frame(W - P);
    for (i = [0 : N]) level(i);
}

figure() lay_on_back(D) model();
