include <../../../lib/figure.scad>
// @name: Student Desk (Chair-Desk Combo)

// One-piece student chair-desk, about 24 x 34 x 31 in. The student faces
// +y. A solid side frame on the right (x = W) carries the seat, the back,
// a book basket under the seat and an 18 x 24 writing surface in front.
// Printed lying on its right side (the frame on the bed): the seat, back,
// basket, desk top and feet all rise from the frame as vertical walls, so
// nothing needs support. Previews render it upright.
W  = 24;                  // overall width (desk top)
FT = mf(1.75);            // side frame thickness (x)
SW = 16;                  // seat width
SZ = 17;  ST = mf(1.25);  // seat height / thickness
SY0 = 1;  SY1 = 17;       // seat front-back extent (back at y = SY0)
BZ0 = 20; BZ1 = 31;       // back rest
TZ = 29;  TT = mf(1.25);  // desk top height / thickness
TY0 = 15; TY1 = 33;       // desk top extent
RUN = 2.5;                // frame runner height
PY  = 2.5;                // back post depth (y)

module on_side() {
    if (PREVIEW) children();
    else translate([0, 0, W]) rotate([0, 90, 0]) children();
}

// Chamfered plate in the y-z plane, thickness t along x (convex shapes).
module cplate(t, k = 0.3) {
    hull() {
        translate([k, 0, 0]) rotate([90, 0, 90]) linear_extrude(t - 2 * k) children();
        rotate([90, 0, 90]) linear_extrude(t) offset(delta = -k) children();
    }
}
module copen(t) translate([-1, 0, 0]) rotate([90, 0, 90]) linear_extrude(t + 2) children();

module frame() {
    k = min(0.3, FT / 4);
    difference() {
        union() {
            cplate(FT, k) polygon([[-1, 0], [TY1, 0], [TY1, RUN], [-1, RUN]]);           // runner
            cplate(FT, k) polygon([[0, 0], [SY1, 0], [SY1, SZ - ST + 0.3], [0, SZ - ST + 0.3]]);  // under seat
            cplate(FT, k) polygon([[0, 0], [PY, 0], [PY, BZ1], [0, BZ1]]);              // back post
            cplate(FT, k) polygon([[TY0 + 1, 0], [TY1 - 2, 0], [TY1 - 2, TZ - TT + 0.3], [TY0 + 1, TZ - TT + 0.3]]); // desk support
            cplate(FT, k) polygon([[SY1 - 1, SZ - 3], [TY0 + 5, TZ - TT + 0.3], [TY0 + 1, TZ - TT + 0.3], [SY1 - 1, SZ]]); // arm brace
        }
        if (DETAILED) {
            copen(FT) polygon([[PY + 1.5, RUN], [SY1 - 2.5, RUN], [SY1 - 2.5, 7], [(PY + SY1 - 1) / 2, 11.5], [PY + 1.5, 7]]);
            copen(FT) polygon([[TY0 + 4.5, RUN], [TY1 - 5, RUN], [TY1 - 5, 18], [TY0 + 4.5, 22]]);
        }
    }
}

module model() on_side() {
    xf = W - FT;              // frame inner face
    xs = xf - SW;             // seat left edge
    translate([xf, 0, 0]) frame();
    // Seat.
    translate([xs, SY0, SZ - ST]) cbox([SW + 0.5, SY1 - SY0, ST]);
    // Back rest on the back post.
    translate([xs, 0, BZ0]) cbox([SW + 0.5, mf(1.5), BZ1 - BZ0]);
    translate([xf - 3, 0, SZ - 0.5]) cbox([3.5, PY, BZ0 - SZ + 1]);   // back bracket
    // Writing surface (cantilevers from the frame; prints as a wall).
    translate([0, TY0, TZ - TT]) cbox([W, TY1 - TY0, TT]);
    if (DETAILED) {
        // Book basket under the seat: floor plus front and left lips.
        translate([xs + 1, SY0 + 2, 4]) cbox([SW - 0.5, SY1 - SY0 - 4, mf(1)]);
        translate([xs + 1, SY1 - 2 - mf(1), 4]) cbox([SW - 0.5, mf(1), 4]);
        translate([xs + 1, SY0 + 2, 4]) cbox([mf(1), SY1 - SY0 - 4, 4]);
    } else {
        translate([xs + 1, SY0 + 2, 4]) cbox([SW - 0.5, SY1 - SY0 - 4, SZ - ST - 4 + 0.5]);
    }
    // Cross feet at the front and back, so it stands on its own.
    for (y = [-1, TY1 - 4]) translate([0, y, 0]) cbox([W, 4, mf(1.5)], bottom = false);
}

figure() model();
