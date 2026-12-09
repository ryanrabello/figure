include <../../../lib/figure.scad>
// @name: Blast Door Frame

// Heavy blast-door frame, 72 wide x 108 tall x 18 deep, with a 36 x 90
// opening (45° corner gussets at the top), a threshold sill, stepped
// reveals on the front, hydraulic housings on the jambs and a ribbed door
// panel slid half open to the left (its hidden half sits inside the jamb).
// The panel is flush with the back face. One solid.
// Print orientation: lay_on_back, so the back face (frame + panel) is on
// the bed and the header does not bridge.
W = 72;  H = 108;  D = 18;
OW = 36; OH = 90;          // clear opening (narrow, so the jamb can hide
JX = (W - OW) / 2;         // the open half of the panel; jamb width 18)
SILL = 1.6;                // threshold height
G45 = 6;                   // top-corner gusset leg
PT = 4;                    // door panel thickness
PW = OW + 2;               // panel width
SLIDE = OW / 2 - 2;        // slid about half open (to -x), stays inside the jamb

module opening2d() polygon([[JX, SILL], [JX + OW, SILL], [JX + OW, OH - G45],
    [JX + OW - G45, OH], [JX + G45, OH], [JX, OH - G45]]);

module model() lay_on_back(D) {
    difference() {
        cbox([W, D, H], bottom = false);
        // opening, through y
        translate([0, D + 1, 0]) rotate([90, 0, 0]) linear_extrude(D + 2) opening2d();
        if (DETAILED) {
            // stepped reveal on the front face (2 in deep, 3 in wide)
            translate([0, -1, 0]) rotate([-90, 0, 0]) mirror([0, 1, 0]) linear_extrude(3)
                offset(delta = 3) opening2d();
            // header light slot
            translate([W / 2 - 14, -1, OH + 7]) cube([28, 2, 2.5]);
        }
    }
    // door panel, flush with the back face, half open
    translate([JX - 1 - SLIDE, D - PT, 0]) {
        cbox([PW, PT, OH + 2], bottom = false);
        if (DETAILED) for (z = [10 : 12 : OH - 8])            // horizontal ribs
            translate([SLIDE + 2, -1.2, z]) hull() {
                cube([PW - SLIDE - 5, 1.3, 3]);
                translate([0, 0.01, 1.2]) cube([PW - SLIDE - 5, 1.29, 0.6]);
            }
        // leading-edge seal strip
        if (DETAILED) translate([PW - 2.5, -1.2, SILL]) cbox([2.5, 1.4, OH - SILL]);
    }
    // hydraulic housings on the jamb faces (front)
    if (DETAILED) for (x = [5, W - 5 - 6]) translate([x, -2, 30])
        hull() {
            translate([0, 2, -2]) cube([6, 0.01, 40]);
            translate([0.6, 0, 0]) cbox([4.8, 2.1, 36]);
        }
}

figure() model();
