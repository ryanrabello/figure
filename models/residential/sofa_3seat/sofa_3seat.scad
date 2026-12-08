include <../../../lib/figure.scad>
// @name: 3-Seat Sofa

W = 84;  D = 36;  H = 34;
ARM_W = 6;   ARM_H = 25;
BACK_D = 8;              // back frame depth (at high y)
BASE_H = 8;              // solid base (stands in for legs)
SEAT_H = 18;             // top of seat cushions

module model() {
    // Solid base, slightly inset from the upholstery.
    cbox([W, D, BASE_H]);
    // Arms.
    for (x = [0, W - ARM_W])
        translate([x, 0, 0]) cbox([ARM_W, D, ARM_H], c = DETAILED ? 1.5 : undef);
    // Back.
    translate([0, D - BACK_D, 0]) cbox([W, BACK_D, H], c = DETAILED ? 1.5 : undef);

    inner = W - 2 * ARM_W;           // 72
    if (!DETAILED) {
        // Seat block.
        translate([ARM_W - 0.5, 0, 0]) cbox([inner + 1, D - BACK_D + 0.5, SEAT_H]);
    } else {
        gap = mg(0.75);
        // Seat deck under the cushions.
        translate([ARM_W - 0.5, 1, 0]) cbox([inner + 1, D - BACK_D, 12], bottom = false);
        // Three seat cushions with gaps.
        cw = (inner - 4 * gap) / 3;
        cd = D - BACK_D - 6 - 1;     // leaves room for back cushions
        for (i = [0 : 2])
            translate([ARM_W + gap + i * (cw + gap), 1, 11.5])
                cbox([cw, cd + 6, SEAT_H - 11.5], c = 1.5);
        // Three back cushions resting on the seat cushions against the back.
        bd = 6;
        for (i = [0 : 2])
            translate([ARM_W + gap + i * (cw + gap), D - BACK_D - bd + 0.5, SEAT_H - 0.5])
                cbox([cw, bd, 13], c = 1.5);
    }
}

figure() model();
