include <../../../lib/figure.scad>
// @name: 55" Flat TV
// @scales: 50

// 55-inch flat-panel TV on a pedestal foot. x = width, y = depth (screen
// face at y = 0), z = height. The panel is thickened so the screen stays
// >= 0.8 mm behind a shallow screen recess. Prints lying on its back (flat
// back on the bed, screen facing up); the pedestal is flush with the back so
// it stands up as a short wall. Real-world inches.

W  = 48.5;          // panel width
PH = 28.0;          // panel height
REC = 0.6;          // screen recess depth (0.3 mm printed)
D  = mf(1.6) + REC; // panel depth
LIFT = 3.0;         // panel bottom above the table
BEZ = mf(0.5);      // bezel width
FOOT_W = 18; FOOT_D = 9; FOOT_H = mf(0.8);
NECK_W = 8;

module model() {
    difference() {
        translate([0, 0, LIFT]) cbox([W, D, PH]);
        if (DETAILED)
            translate([BEZ, -1, LIFT + BEZ + 0.6])
                cube([W - 2 * BEZ, REC + 1, PH - 2 * BEZ - 0.6]);
    }
    // Pedestal foot (flush with the back) and neck.
    translate([W / 2 - FOOT_W / 2, D - FOOT_D, 0])
        cbox([FOOT_W, FOOT_D, FOOT_H]);
    translate([W / 2 - NECK_W / 2, D - FOOT_D + 2, 0])
        cbox([NECK_W, FOOT_D - 2, LIFT + 1]);
}

figure() lay_on_back(D) model();
