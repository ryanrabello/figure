include <../../../lib/figure.scad>
// @name: Mobile Whiteboard

// Mobile whiteboard (72 x 48 board) on two uprights with a low cross rail
// and a solid base, all one solid. Board face at -y.
// Printed lying on its left side (x = 0 on the bed): base, board, rail and
// uprights all become vertical walls, and the far upright only bridges
// 20 in between the rail and the board.
BW = 72;  BH = 48;          // board
UW = 2.5;                   // upright width (x)
UD = mf(2);                 // upright depth (y)
W  = BW + 2 * UW;           // overall width
B0 = 30;                    // board bottom
UH = B0 + BH + 2;           // upright height
BT = mf(1.25);              // board thickness
FT = BT + 1.2;               // frame trim thickness
BD = 22;  BZ = 3;           // base depth, height

module on_side() {
    if (PREVIEW) children();
    else rotate([0, -90, 0]) children();
}

module model() on_side() {
    // solid base
    translate([0, -BD/2, 0]) cbox([W, BD, BZ], c = 1);
    // uprights
    for (x = [0, W - UW]) translate([x, -UD/2, 0]) cbox([UW, UD, UH], bottom = false);
    // low cross rail
    translate([UW - 0.5, -UD/2, 8]) cbox([BW + 1, UD, 2.5]);
    // board with a raised trim frame
    translate([UW - 0.5, -BT/2, B0]) cbox([BW + 1, BT, BH]);
    if (DETAILED) {
        translate([UW - 0.5, -FT/2, B0]) difference() {
            cbox([BW + 1, FT, BH]);
            translate([1.5, -1, 1.5]) cube([BW - 2, FT + 2, BH - 3]);
        }
        // marker tray along the bottom of the face
        translate([UW + 6, -FT/2 - 3, B0]) cbox([BW - 12, 3.5, 1.5]);
        translate([UW + 6, -FT/2 - 3, B0]) cbox([BW - 12, mf(0.8), 2.2]);
    }
}

figure() model();
