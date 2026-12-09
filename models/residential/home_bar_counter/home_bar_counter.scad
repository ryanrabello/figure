include <../../../lib/figure.scad>
// @name: Home Bar Counter

// Straight home bar, 96 L x 24 D x 42 H. Guest side faces front (y = 0):
// a raised bar top overhangs it with a 45° cove underneath, a foot rail runs
// near the floor on a continuous 45° bracket with decorative brackets, and
// the front has recessed raised-panel fronts between pilasters. The
// bartender side (back) steps down to a 36 high work counter. Prints
// upright. Real-world inches.
L = 96;  D = 24;
H = 42;  WORK_H = 36;
FRONT_Y = 9;                 // guest-side face of the cabinet
TOP_T = 1.5;  TOP_D = 13;    // bar top depth (overhangs FRONT_Y - 0 = 9)
WALL_D = 4;                  // raised knee wall under the bar top
RAIL_Z = 8;                  // foot rail centre height
PANELS = 4;

// Recess into face y = yf with a 45° ceiling: (x, z, w, h), depth dp.
module recess(x, z, w, h, dp, yf)
    hull() {
        translate([x, yf - 1, z]) cube([w, 1.01, h]);
        translate([x, yf, z]) cube([w, dp, h - dp]);
    }

// Vertical V-groove on face y = yf.
module vgroove(x, z0, z1, yf, g = 0.5)
    hull() {
        translate([x, yf, z0 + g]) rotate(45)
            translate([-g / sqrt(2), -g / sqrt(2), 0]) cube([g * sqrt(2), g * sqrt(2), z1 - z0 - 2 * g]);
        translate([x, yf, z0]) cube(0.01, center = true);
        translate([x, yf, z1]) cube(0.01, center = true);
    }

// Foot rail profile in (y, z), extruded along x: a 45° bracket up from the
// face to a rounded rail.
module rail_profile()
    polygon([[FRONT_Y + 0.5, RAIL_Z - 4.8], [FRONT_Y - 3.6, RAIL_Z - 0.7],
             [FRONT_Y - 4.4, RAIL_Z + 0.1], [FRONT_Y - 4.4, RAIL_Z + 0.9],
             [FRONT_Y - 3.9, RAIL_Z + 1.4], [FRONT_Y - 2.8, RAIL_Z + 1.4],
             [FRONT_Y - 2.3, RAIL_Z + 0.9], [FRONT_Y + 0.5, RAIL_Z + 0.9]]);

module model() {
    difference() {
        union() {
            // Cabinet body up to the work counter, and the raised knee wall.
            translate([0, FRONT_Y, 0]) cbox([L, D - FRONT_Y, WORK_H - TOP_T + 0.2]);
            translate([0, FRONT_Y, 0]) cbox([L, WALL_D, H - TOP_T + 0.2]);
        }
        if (DETAILED) {
            // Raised-panel fronts: a recessed field with a proud inner panel.
            pw = (L - 6) / PANELS;
            for (i = [0 : PANELS - 1])
                recess(3 + i * pw + 2, 13, pw - 4, 18, 0.6, FRONT_Y);
            // Pilaster grooves between the panels.
            for (i = [0 : PANELS]) for (dx = [-0.9, 0.9])
                vgroove(3 + i * pw + dx, 12, 32.5, FRONT_Y);
            // End panel (right side, x = L).
            translate([L, 0, 0]) rotate(90)
                recess(FRONT_Y + 3, 13, D - FRONT_Y - 6, 18, 0.6, 0);
        }
    }
    if (DETAILED) {
        pw = (L - 6) / PANELS;
        for (i = [0 : PANELS - 1])
            translate([3 + i * pw + 3.5, FRONT_Y - 0.01, 14.5])
                hull() {
                    translate([0, 0.6, 0]) cube([pw - 7, 0.01, 15.1]);
                    translate([0.5, 0.21, 0.4]) cube([pw - 8, 0.01, 14.3]);
                }
        // Base trim and the top moulding under the cove.
        translate([-0.4, FRONT_Y - 0.6, 0]) cbox([L + 0.8, D - FRONT_Y + 0.6, 2.5], bottom = false);
        // Foot rail on its 45° bracket, with brackets every few feet.
        translate([1.5, 0, 0]) rotate([90, 0, 90]) linear_extrude(L - 3) rail_profile();
        for (x = [6 : (L - 12) / 4 : L - 5])
            translate([x - 0.8, 0, 0]) rotate([90, 0, 90]) linear_extrude(mf(1.6))
                polygon([[FRONT_Y + 0.5, RAIL_Z - 6], [FRONT_Y - 3.6, RAIL_Z - 1.9],
                         [FRONT_Y - 3.6, RAIL_Z], [FRONT_Y + 0.5, RAIL_Z]]);
    }
    // Bar top with a 45° cove down to the knee wall.
    ov = FRONT_Y;                       // overhang
    hull() {
        translate([0, FRONT_Y, H - TOP_T - ov - 0.3]) cube([L, WALL_D, 0.01]);
        translate([0, 0, H - TOP_T - 0.01]) cube([L, TOP_D, 0.01]);
    }
    translate([-0.01, 0, H - TOP_T]) cbox([L + 0.02, TOP_D, TOP_T], bottom = false);
    // Work counter on the bartender side.
    translate([0, FRONT_Y + WALL_D - 0.5, WORK_H - TOP_T])
        cbox([L, D - FRONT_Y - WALL_D + 0.5, TOP_T]);
}

figure() model();
