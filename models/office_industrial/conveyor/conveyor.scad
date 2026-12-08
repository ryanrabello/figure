include <../../../lib/figure.scad>
// @name: Roller Conveyor

// 10 ft gravity roller conveyor section, 26 wide over the side rails,
// rollers at 28 in (top). Rollers are ridges across a deck between the side
// rails; two panel legs with foot plates carry it.
// Printed lying on its back (one side rail on the bed): rails, deck and
// legs become vertical walls and the rollers vertical ribs.
L  = 120;  D = 26;
RT = mf(2);         // side rail thickness
TOP = 28;           // rail top
RH = 6;             // rail depth
RD = 1.9;           // roller diameter
PITCH = 3;
LT = mf(2.5);       // panel leg thickness
LX = [6, L - 6 - LT];

module model() lay_on_back(D) {
    // side rails (channels)
    for (y = [0, D - RT]) translate([0, y, TOP - RH]) cbox([L, RT, RH]);
    if (DETAILED) {
        // deck and roller ridges
        translate([0.5, RT - 0.5, TOP - RH + 0.3]) cube([L - 1, D - 2*RT + 1, RH - 1]);  // full rail depth: no bridges when lying
        for (x = [2 : PITCH : L - 1.5]) translate([x, RT - 0.5, TOP - 0.4])
            rotate([-90, 0, 0]) cylinder(h = D - 2*RT + 1, d = RD, $fn = 16);
        // rail lips
        for (y = [0, D - RT]) translate([0, y, TOP - RH]) cbox([L, RT, 1.2]);
    } else {
        translate([0, 0, TOP - RH]) cbox([L, D, RH]);
    }
    // panel legs with foot plates and a cross rail
    for (x = LX) {
        translate([x, 0, 0]) cbox([LT, D, TOP - RH + 0.5], bottom = false);
        if (DETAILED) translate([x - 2, 0, 0]) cbox([LT + 4, D, 1.5], bottom = false);
    }
    if (DETAILED) translate([LX[0], D - mf(2), 8]) cbox([LX[1] - LX[0] + LT, mf(2), 2]);  // on the print bed
}

figure() model();
