include <../../../lib/figure.scad>
// @name: Picture Frame
// @scales: 50

// Standing picture frame, 8 wide x 10 tall, leaning back 15° on a solid
// kickstand; about 6 deep overall. The picture is recessed behind the frame
// and shows a raised mountain and sun. Fits a bookcase opening
// (SHELF_ITEM_MAX_H x SHELF_ITEM_MAX_D). Real-world inches.
//
// Printability: the frame is sunk slightly and clipped at z = 0 for a flat
// foot. The recess ceiling and the sun's rim are cut at 45° in the frame's
// own plane, which the 15° lean turns into 60° from straight down, so
// nothing bridges.

W = 8;  H = 10;
T      = 2.0;                 // frame thickness (front to back)
BORDER = mf(1.6);             // frame moulding width
RD     = 0.6;                 // picture recess depth
LEAN   = 15;                  // degrees back from vertical
KICK_W = 2.4;                 // kickstand width
KICK_Z = 6.0;                 // kickstand meets the frame back this high (local)
KICK_Y = 6.0;                 // kickstand foot reaches this far back (world)

PW = W - 2 * BORDER;  PH = H - 2 * BORDER;    // picture opening

// Frame upright in local coordinates: front face at y = 0, back at y = T.
module frame_local() {
    difference() {
        cbox([W, T, H], bottom = false);
        // Recess: full opening at the front; the ceiling slopes down 45°.
        translate([BORDER, 0, BORDER]) hull() {
            translate([0, -0.1, 0]) cube([PW, 0.1, PH]);
            translate([0, RD - 0.01, 0]) cube([PW, 0.01, PH - RD]);
        }
    }
    // Picture: raised mountains with 45° sides, and a sun with a 45° rim.
    P = 0.35;                                  // relief height
    translate([BORDER, RD - P, BORDER - 0.01]) {
        for (m = [[0.1, 1.6], [1.6, 1.55]])    // [left x, half base]
            translate([m[0], 0, 0]) rotate([-90, 0, 0])
                linear_extrude(P + 0.01)
                    polygon([[0, 0], [2 * m[1], 0], [m[1], -m[1]]]);
        translate([PW - 1.4, 0, PH - 1.6]) rotate([-90, 0, 0])
            cylinder(h = P + 0.01, r1 = 0.9 - P, r2 = 0.9, $fn = 32);
    }
}

// Tilt back about the bottom front edge, then sink so the whole bottom face
// is below the shelf.
SINK = T * sin(LEAN);
module frame_world() translate([0, 0, -SINK]) rotate([-LEAN, 0, 0]) children();

module model() {
    intersection() {
        union() {
            frame_world() frame_local();
            // Kickstand: a solid wedge from the frame back down to the floor.
            hull() {
                frame_world() translate([(W - KICK_W) / 2, T - 0.1, 0])
                    cube([KICK_W, 0.1, KICK_Z]);
                translate([(W - KICK_W) / 2 + 0.4, KICK_Y - 1, 0])
                    cube([KICK_W - 0.8, 1, 0.8]);
            }
        }
        translate([-1, -2, 0]) cube([W + 2, KICK_Y + 4, H + 2]);
    }
}

figure() model();
