include <../../../lib/figure.scad>
// @name: Lounge Chair

// Modern boxy lounge armchair, front at y = 0: block arms and back over a
// recessed plinth, with a loose seat cushion and back cushion.
W = 32;  D = 32;  H = 30;
ARM_W = 6;   ARM_H = 23;
BACK_D = 7;
PL = 3;                  // plinth height
SEAT_H = 17;             // top of the seat cushion
C = DETAILED ? 1.5 : undef;

module model() {
    // recessed plinth; its top flares out at 45° to the upholstered shell
    hull() {
        translate([1.5, 1.5, 0]) cbox([W - 3, D - 3, PL], bottom = false);
        translate([0, 0, PL + 1.5]) cbox([W, D, 1]);
    }
    // arms and back
    for (x = [0, W - ARM_W]) translate([x, 0, PL]) cbox([ARM_W, D, ARM_H - PL], c = C);
    translate([0, D - BACK_D, PL]) cbox([W, BACK_D, H - PL], c = C);
    inner = W - 2 * ARM_W;
    if (DETAILED) {
        // seat deck, cushion and back cushion
        translate([ARM_W - 0.5, 0.5, PL]) cbox([inner + 1, D - BACK_D, 10], bottom = false);
        translate([ARM_W + 0.4, 0.5, 12.5]) cbox([inner - 0.8, D - BACK_D - 4, SEAT_H - 12.5], c = 1.5);
        translate([ARM_W + 0.4, D - BACK_D - 5, SEAT_H - 0.5]) cbox([inner - 0.8, 5.5, 11], c = 1.5);
    } else {
        translate([ARM_W - 0.5, 0, PL]) cbox([inner + 1, D - BACK_D + 0.5, SEAT_H - PL]);
    }
}

figure() model();
