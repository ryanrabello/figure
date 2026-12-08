include <../../../lib/figure.scad>
// @name: Bookcase

// Empty modular bookcase. Books and decor are separate models sized to the
// fit system (lib/figure.scad), so every opening is exactly
// SHELF_OPEN_W x SHELF_OPEN_H x SHELF_OPEN_D at every scale. Panels use mf(),
// so at small scales the exterior grows while the openings stay fixed.

N      = 5;                       // openings
T      = mf(0.75);                // sides, shelves, top
BACK   = mf(0.25);                // back panel
KICK_H = DETAILED ? 1.5 : 0;      // toe kick below the bottom shelf
KICK_R = 1;                       // toe kick recess from the front
BASE_H = DETAILED ? KICK_H + T : max(3, T);   // floor to first opening

W = SHELF_OPEN_W + 2 * T;
D = SHELF_OPEN_D + BACK;
H = BASE_H + N * SHELF_OPEN_H + (N - 1) * T + T;

// Bottom of opening i (0 = lowest).
function open_z(i) = BASE_H + i * (SHELF_OPEN_H + T);

echo(str("Bookcase exterior (in): ", W, " x ", D, " x ", H,
         "  (mm): ", W * IN, " x ", D * IN, " x ", H * IN));

module model() {
    // Built from chamfered panels so every visible edge is softened. Inner
    // panels run half a panel into their neighbours to hide end chamfers.
    for (x = [0, W - T]) translate([x, 0, 0]) cbox([T, D, H]);       // sides
    translate([0, D - BACK, 0]) cbox([W, BACK, H]);                   // back
    translate([0, 0, H - T]) cbox([W, D, T]);                         // top
    for (i = [0 : N - 1])                                             // shelves
        translate([T / 2, 0, open_z(i) - (i == 0 ? BASE_H - KICK_H : T)])
            cbox([W - T, D - BACK / 2, i == 0 ? BASE_H - KICK_H : T]);
    if (DETAILED)                                                     // toe kick
        translate([T / 2, KICK_R, 0])
            cbox([W - T, D - KICK_R - BACK / 2, KICK_H + T / 2]);
}

// Printed on its back: the solid back panel on the bed, openings facing up.
figure() lay_on_back(D) model();
