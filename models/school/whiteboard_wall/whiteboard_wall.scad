include <../../../lib/figure.scad>
// @name: Wall Whiteboard

// 8 ft x 4 ft wall-mounted whiteboard with an aluminium frame, a marker
// tray along the bottom and a map rail along the top. Face at y = 0, wall
// side (back) at y = D; z = 0 is the underside of the marker tray (mount it
// with the tray about 36 in above the floor).
// Printed lying on its back (lay_on_back): the frame, tray and rail all
// rise from the back face, and the tray's channel is a 45° V.
BW = 96;  BH = 48;          // board
TRAY_H = 3;                 // marker tray height (below the board)
RAIL_H = 2;                 // map rail above the frame
H  = TRAY_H + BH + RAIL_H;
D  = mf(1);                 // board thickness behind the face
FR = max(0.5, mm2in(0.4));  // frame lip proud of the writing surface
FW = 1.25;                  // frame width
TD = max(4, mf(1) + 1);     // tray depth in front of the face

module model() lay_on_back(D + FR) {
    yb = D + FR;            // back plane
    // Board with frame: the writing surface is recessed FR behind the frame.
    difference() {
        translate([0, 0, TRAY_H - 0.5]) cbox([BW, yb, BH + 1]);
        if (DETAILED)
            translate([FW, -1, TRAY_H + FW]) cube([BW - 2 * FW, FR + 1, BH - 2 * FW]);
    }
    // Marker tray: a block in front of the board with a 45° V channel.
    difference() {
        translate([2, -TD, 0]) cbox([BW - 4, TD + yb, TRAY_H + 0.5]);
        if (DETAILED) {
            v = min(TD - 1.5, 2 * (TRAY_H - 1));    // V width at the top
            translate([4, -TD / 2, TRAY_H + 0.5]) rotate([90, 0, 90])
                linear_extrude(BW - 8)
                polygon([[-v / 2, 0.01], [v / 2, 0.01], [0, -0.42 * v]]);   // shallower than 45°: steep when laid on its back
        }
    }
    if (DETAILED) {
        // Eraser and two markers in the tray.
        translate([10, -TD / 2 - 1, TRAY_H - 1.5]) cbox([5, 2, 2.5]);
        for (x = [20, 23]) translate([x, -TD / 2 - 0.8, TRAY_H - 1.5]) cbox([mf(1.6), 1.6, 2.2]);
    }
    // Map rail along the top, with a V groove for clips.
    difference() {
        translate([0, FR / 2, H - RAIL_H - 0.5]) cbox([BW, yb - FR / 2, RAIL_H + 0.5]);
        if (DETAILED)
            translate([-1, FR / 2, H - RAIL_H / 2]) rotate([45, 0, 0])
                cube([BW + 2, mg(0.6), mg(0.6)], center = false);
    }
}

figure() model();
