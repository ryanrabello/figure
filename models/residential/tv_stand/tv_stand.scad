include <../../../lib/figure.scad>
// @name: TV Stand

// 60 x 18 x 20 media console with three open cubbies and a toe kick.
// Printed on its solid back, cubbies facing up (no bridges).
W = 60;  D = 18;  H = 20;
N      = 3;                  // cubbies
T      = mf(1);              // sides, dividers, top, bottom
BACK   = mf(0.5);
KICK_H = 2.5;  KICK_R = 1;   // toe kick height and recess

module model() {
    ow = (W - (N + 1) * T) / N;                  // opening width
    // Sides and dividers.
    for (i = [0 : N])
        translate([i * (ow + T), 0, KICK_H]) cbox([T, D, H - KICK_H]);
    // Back, top, bottom.
    translate([0, D - BACK, KICK_H]) cbox([W, BACK, H - KICK_H]);
    translate([0, 0, H - T]) cbox([W, D, T]);
    translate([0, 0, KICK_H]) cbox([W, D, T]);
    // Recessed plinth.
    translate([T / 2, KICK_R, 0]) cbox([W - T, D - KICK_R, KICK_H + T / 2]);
}

figure() lay_on_back(D) model();
