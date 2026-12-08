include <../../../lib/figure.scad>
// @name: L-Shaped Desk

// L-shaped office desk, 72 x 72. The main run (30 deep) is along the back
// (high y), the return (24 deep) along the left side (low x); the user sits
// in the inside corner. A drawer pedestal carries the right end of the main
// run and a panel leg the front end of the return.
// Printed upside down (desk top on the bed) so the top never bridges.
S  = 72;            // overall size, both directions
MD = 30;            // main run depth
RD = 24;            // return depth
H  = 29;
T  = mf(1.5);
PW = 16;            // pedestal width
PL = mf(1.75);      // panel leg thickness
MP = mf(1);         // modesty panel thickness
G  = mg(0.8);  GD = 0.8;  HD = mf(1);

module upside_down(d, h) {
    if (PREVIEW) children();
    else translate([0, d, h]) rotate([180, 0, 0]) children();
}

module top() {
    // one hull per wing, unioned (the corner overlaps)
    translate([0, S - MD, H - T]) cbox([S, MD, T]);
    translate([0, 0, H - T]) cbox([RD, S, T]);
}

module model() upside_down(S, H) {
    top();
    hh = H - T + 0.5;
    // drawer pedestal under the right end of the main run, front at y = S - MD
    px = S - PW - 0.5;  py = S - MD + 1;
    translate([px, py, 0]) difference() {
        cbox([PW, MD - 2, hh], bottom = false);
        if (DETAILED) {
            translate([-1, -1, -1]) cube([PW + 2, 2, 4]);                 // toe kick
            for (z = [15, 22]) translate([-1, -1, z - G/2]) cube([PW + 2, GD + 1, G]);
        }
    }
    if (DETAILED) for (z = [24.5, 18.5, 11])
        translate([px + PW/2 - 3, py - HD, z]) cbox([6, HD + 0.5, mf(1)]);
    // panel leg under the front end of the return
    translate([1, 1, 0]) cbox([RD - 2, PL, hh], bottom = false);
    // modesty panels: behind the main run and along the outside of the return
    translate([4, S - 5, 10]) cbox([px - 3.5, MP, hh - 10]);
    translate([4, 1, 10]) cbox([MP, S - 5, hh - 10]);
}

figure() model();
