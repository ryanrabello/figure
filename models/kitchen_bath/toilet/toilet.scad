include <../../../lib/figure.scad>
// @name: Toilet

// Standard two-piece toilet, real-world inches.
// x = width (15), y = depth (28, tank at the back), z = height (30).
W  = 15;     // overall width
D  = 28;     // overall depth
H  = 30;     // top of tank lid
TD = 8;      // tank depth
SEAT = 15;   // top of bowl rim
LID  = mf(1.2);  // closed lid thickness

// Elliptical solid centred on (cx, cy): wx by wy footprint, z0..z0+h.
module oval(cx, cy, wx, wy, z0, h) {
    translate([cx, cy, z0]) scale([1, wy / wx, 1]) ccyl(h = h, d = wx);
}

module bowl() {
    cy = (D - TD) / 2 + 1;   // bowl centre, slightly forward of the tank
    // Pedestal flares out into the bowl at well under 45 degrees.
    hull() {
        oval(W / 2, cy + 2, 9, 13, 0, 3);
        oval(W / 2, cy, 14, 19, SEAT - 4, 4);
    }
    // Neck joining bowl to tank.
    translate([W / 2 - 4, D - TD - 4, 0]) cbox([8, 6, SEAT]);
    if (DETAILED) {
        // Closed lid: slightly inset so it sits on the rim (no overhang).
        oval(W / 2, cy, 13.4, 18.4, SEAT - 0.01, LID);
        // Hinge block behind the lid.
        translate([W / 2 - 3, D - TD - 2.5, SEAT - 0.01]) cbox([6, 2.5, mf(1.6)]);
    }
}

module tank() {
    tz = SEAT + 1;   // tank body starts just above the rim
    translate([0, D - TD, 0]) {
        // Tank body sits above the bowl; its underside slopes back at 45
        // degrees to a slim support against the wall, so no overhang.
        hull() {
            translate([0.5, 0, tz]) cbox([W - 1, TD, H - tz - (DETAILED ? 1.2 : 0)]);
            translate([1.5, TD - 2.5, 0]) cbox([W - 3, 2.5, tz - 6.5]);
        }
        if (DETAILED) {
            // Tank lid: a separate chamfered slab gives a visible seam.
            translate([0, -0.3, H - 1.6]) cbox([W, TD + 0.3, 1.6]);
            // Flush button on top.
            translate([W / 2, TD / 2, H - 0.01]) ccyl(h = mf(0.8), d = 2.4);
        }
    }
}

module model() {
    bowl();
    tank();
}

figure() model();
