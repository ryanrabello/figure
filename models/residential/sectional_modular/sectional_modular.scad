include <../../../lib/figure.scad>
// @name: Modular Sectional (kit)
// @parts: armless corner arm_left arm_right chaise ottoman

// Modular sectional sofa, sofa_3seat style, real-world inches. Every module
// shares the seat height (18), overall height (34), depth (36) and back
// (8 deep), and every side face is flat, so any two modules butt together
// flush in any layout. Each module is built facing the front (y = 0) with its
// back along y = depth.
//
//   armless    36 x 36 seat module.
//   corner     36 x 36 with a back on the rear and the right side. Rotate it
//              90° to turn the other way (it is symmetric about its diagonal).
//   arm_left   36 x 36 seat with an arm on its left end (as you face it).
//   arm_right  36 x 36 seat with an arm on its right end.
//   chaise     36 wide x 66 deep lounge; put its back in line with the backs.
//   ottoman    36 x 36 at seat height.
//
// Seat and back cushions stop half a cushion gap short of each side face, so
// neighbouring modules show the same gap as cushions within a module.
// PART = "all" previews an L: arm_left, armless, corner, then a return of
// armless and chaise.

MW = 36;  D = 36;  H = 34;
SEAT_H = 18;
BACK_D = 8;
BASE_H = 8;
ARM_W = 6;  ARM_H = 25;
CHAISE_D = 66;
BD = 6;                      // back cushion depth
GAP = mg(0.75);              // cushion gap
HG = GAP / 2;                // cushion inset from a side face
DECK_H = 12;                 // top of the deck under the seat cushions

module seat_cushion(x0, x1, y0, y1)
    translate([x0, y0, DECK_H - 0.5]) cbox([x1 - x0, y1 - y0, SEAT_H - DECK_H + 0.5], c = 1.5);
module back_cushion(x0, x1, y0, y1)
    translate([x0, y0, SEAT_H - 0.5]) cbox([x1 - x0, y1 - y0, 13], c = 1.5);

// Straight seat module, w wide and d deep. arm: -1 left, 0 none, 1 right.
module seat_module(w = MW, d = D, arm = 0) {
    yb = d - BACK_D;                         // front of the back frame
    xa = arm < 0 ? ARM_W : 0;                // seat span between arms
    xb = arm > 0 ? w - ARM_W : w;
    translate([0, yb, 0]) cbox([w, BACK_D, H]);
    if (arm != 0) translate([arm < 0 ? 0 : w - ARM_W, 0, 0]) cbox([ARM_W, d, ARM_H], c = DETAILED ? 1.2 : undef);
    if (!DETAILED) cbox([w, yb + 0.5, SEAT_H]);
    else {
        cbox([w, yb + 0.5, DECK_H]);         // base + deck, full width
        seat_cushion(xa + (arm < 0 ? GAP : HG), xb - (arm > 0 ? GAP : HG), 0, yb + 0.5);
        back_cushion(xa + (arm < 0 ? GAP : HG), xb - (arm > 0 ? GAP : HG), yb - BD + 0.5, yb + 0.5);
    }
}

// Corner: backs along the rear (y = D) and the right side (x = MW).
module corner() {
    xb = MW - BACK_D;  yb = D - BACK_D;
    translate([0, yb, 0]) cbox([MW, BACK_D, H]);
    translate([xb, 0, 0]) cbox([BACK_D, D, H]);
    if (!DETAILED) cbox([xb + 0.5, yb + 0.5, SEAT_H]);
    else {
        cbox([xb + 0.5, yb + 0.5, DECK_H]);
        seat_cushion(HG, xb + 0.5, 0, yb + 0.5);
        back_cushion(HG, xb + 0.5, yb - BD + 0.5, yb + 0.5);              // rear
        back_cushion(xb - BD + 0.5, xb + 0.5, HG, yb - BD + 0.5 - GAP);   // side
    }
}

module ottoman() {
    if (!DETAILED) cbox([MW, D, SEAT_H]);
    else {
        cbox([MW, D, DECK_H]);
        seat_cushion(HG, MW - HG, HG, D - HG);
    }
}

module part(p) {
    if (p == "armless") seat_module();
    else if (p == "arm_left") seat_module(arm = -1);
    else if (p == "arm_right") seat_module(arm = 1);
    else if (p == "chaise") seat_module(d = CHAISE_D);
    else if (p == "corner") corner();
    else if (p == "ottoman") ottoman();
}

// Example L: arm_left, armless, corner along the back; the return (armless,
// chaise) runs forward from the corner with its backs along the right.
module assembled() {
    part("arm_left");
    translate([MW, 0, 0]) part("armless");
    translate([2 * MW, 0, 0]) part("corner");
    translate([2 * MW, 0, 0]) rotate(-90) part("armless");
    translate([3 * MW - CHAISE_D, -MW, 0]) rotate(-90) part("chaise");
}

figure()
    if (PART == "all") assembled();
    else part(PART);
