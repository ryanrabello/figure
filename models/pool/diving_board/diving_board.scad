include <../../../lib/figure.scad>
// @name: Diving Board

// Residential springboard, 8 ft x 20 in, 26 in above the deck on a solid
// stand, on a chunk of pool deck whose front end drops to the water surface
// (6 in below the coping, like the pools). The cantilever is carried by a
// 45° bracket web on the centre line: its front edge rises at 45° from the
// deck to the board tip, and a 45° V keel under the board joins the web to
// the board edges, so nothing overhangs more than 45°.
BL = 96;  BW = 20;  BT = 2;         // board
WEB = mf(4);                         // bracket web thickness
WZ = max(3, mm2in(1.2));             // water surface height
TOP = WZ + max(6, mm2in(0.8));       // deck / coping top
ZB = TOP + 26;                       // board top
KEEL = (BW - WEB) / 2;               // V keel depth (45°)
X0 = -12;  EDGE = 80;  X1 = 116;     // slab start, pool edge, slab end
SW = 40;  Y = SW / 2;                // slab width, board centre line
STAND = [26, 24];                    // stand footprint (x, y)

module xz(t) { rotate([90, 0, 0]) linear_extrude(t, center = true) children(); }

module model() {
    k = CHAMFER_MM / IN;
    // deck chunk with the water at the front
    difference() {
        translate([X0, 0, 0]) cbox([X1 - X0, SW, TOP], bottom = false);
        hull() {
            translate([EDGE, -1, WZ]) cube([X1, SW + 2, TOP - WZ - k]);
            translate([EDGE - k, -1, TOP - 0.01]) cube([X1, SW + 2, 1]);
        }
        if (DETAILED)   // coping groove 12 in back from the edge
            translate([EDGE - 12 - mg(1), -1, TOP - mm2in(0.3)]) cube([mg(1), SW + 2, 1]);
    }
    translate([0, Y, 0]) {
        // stand: tapered pedestal with a panel recess
        difference() {
            hull() {
                translate([0, -STAND[1] / 2, TOP - 0.01]) cbox([STAND[0], STAND[1], 2], bottom = false);
                translate([2, -BW / 2, ZB - BT - KEEL - 1]) cbox([STAND[0] - 4, BW, 1], bottom = false);
            }
            if (DETAILED) for (s = [-1, 1])
                translate([5, s * (STAND[1] / 2 - 1.5) - 1, TOP + 4])
                    rotate([s * 4, 0, 0]) cube([STAND[0] - 10, 2, 12]);
        }
        // bracket web: 45° front edge from the deck to the board tip
        xz(WEB) polygon([[STAND[0] / 2, TOP - 0.01], [BL - (ZB - BT - TOP), TOP - 0.01],
                         [BL, ZB - BT], [STAND[0] / 2, ZB - BT]]);
        // V keel under the board (45° sides), tip chamfered at 45°
        hull() {
            translate([0, -BW / 2, ZB - BT - 0.01]) cube([BL, BW, 0.01]);
            translate([0, -WEB / 2, ZB - BT - KEEL]) cube([BL - KEEL, WEB, 0.01]);
        }
        // board
        difference() {
            translate([0, -BW / 2, ZB - BT]) cbox([BL, BW, BT], bottom = false);
            if (DETAILED) {   // non-slip tread outline
                g = mg(1);  d = mm2in(0.3);
                translate([BL * 0.35, -BW / 2 + 2, ZB - d]) difference() {
                    cube([BL * 0.6, BW - 4, 1]);
                    translate([g, g, -1]) cube([BL * 0.6 - 2 * g, BW - 4 - 2 * g, 3]);
                }
            }
        }
        // rear anchor block
        if (DETAILED) translate([-8, -6, TOP - 0.01]) cbox([9, 12, 6], bottom = false);
    }
}

figure() model();
