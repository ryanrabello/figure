include <../../../lib/figure.scad>
// @name: Books (Stack)
// @scales: 50

// Four books lying flat in a slightly twisted, offset stack, about 10 wide,
// topped with a small decorative ball. Fits a bookcase opening
// (SHELF_ITEM_MAX_H x SHELF_ITEM_MAX_D). Each book sits wholly inside the
// footprint of the one below, and their 45° bottom chamfers give a seam
// between covers, so nothing overhangs. Real-world inches.

// [width (x), depth (y), thickness (z), x offset, y offset, twist°], bottom up.
// Offsets are the book's centre relative to the stack centre.
BOOKS = [
    [10.0, 7.5, 1.8,  0.0,  0.0,  0],
    [ 9.2, 7.0, 1.6,  0.2,  0.0,  2],
    [ 8.6, 6.3, 2.0,  0.1,  0.1, -1],
    [ 7.6, 5.6, 1.7,  0.2,  0.0,  3],
];
BALL_D = 3.2;
D = BOOKS[0][1];
W = BOOKS[0][0];

function zat(i) = i == 0 ? 0 : zat(i - 1) + BOOKS[i - 1][2];
TOP = zat(len(BOOKS));

// A sphere hulled down to a small disc so its underside is a 45° cone that
// prints without support. zc: centre height (slightly less than r so it sits
// a little into the book below).
module ball(r) {
    zc = r * 0.9;
    rotate_extrude($fn = 48) hull() {
        intersection() {
            translate([0, zc]) circle(r = r, $fn = 48);
            translate([0, -1]) square([r + 1, 2 * r + 2]);
        }
        square([r * sqrt(2) - zc + 0.25, 0.01]);
    }
}

module model() {
    translate([W / 2, D / 2, 0]) {
        for (i = [0 : len(BOOKS) - 1]) let(b = BOOKS[i])
            // 0.02 sink so each book fuses to the one below.
            translate([b[3], b[4], zat(i) - (i > 0 ? 0.02 : 0)]) rotate(b[5])
                translate([-b[0] / 2, -b[1] / 2, 0])
                    cbox([b[0], b[1], b[2] + (i > 0 ? 0.02 : 0)], c = 0.5,
                         bottom = i > 0);
        let(t = BOOKS[len(BOOKS) - 1])
            translate([t[3] + 1.2, t[4] - 0.6, TOP - 0.05]) ball(BALL_D / 2);
    }
}

echo(str("books_stack: ", W, " W x ", D, " D x ", TOP + BALL_D * 0.9, " H in"));
figure() model();
