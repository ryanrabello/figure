include <../../../lib/figure.scad>
// @name: Books (Bookends)
// @scales: 50

// A row of upright books held by two quarter-round bookends, 16 wide, for
// one bookcase opening (fits SHELF_ITEM_MAX_H x SHELF_ITEM_MAX_D). Book backs
// are flush. The bookends' curved faces turn upward, so nothing overhangs.
// Real-world inches.

// [spine thickness, height, depth] per book. Spines >= mf().
BOOKS = [
    [1.8, 9.0, 8.0], [2.2, 10.0, 8.5], [1.6, 8.5, 7.5],
    [2.0, 9.5, 8.0], [2.4, 8.0, 7.0], [2.0, 9.0, 8.0],
];
D = max([for (b = BOOKS) b[2]]);

END_W = 2.0;                      // bookend thickness at its base (x)
END_H = 6.5;                      // bookend height
END_D = 5.0;                      // bookend depth (y)
END_C = 0.5;                      // edge chamfer

GROOVE = 0.5;                     // spine band: 45° V-groove, 1 tall
module groove(w, z)
    translate([-0.1, 0, z]) rotate([45, 0, 0])
        cube([w + 0.2, GROOVE * sqrt(2), GROOVE * sqrt(2)]);

module book(b, bands) {
    difference() {
        cbox([b[0], b[2], b[1]], c = 0.5, bottom = false);
        if (bands) for (z = [1.2, b[1] - 2.2]) groove(b[0], z);
    }
}

function xat(i) = i == 0 ? 0 : xat(i - 1) + mf(BOOKS[i - 1][0]);
BW = xat(len(BOOKS));
W = BW + 2 * END_W;

// Quarter ellipse in x-z: flat face on x = 0, curve falling to x = a.
module quarter(a, h)
    intersection() {
        scale([a, h]) circle(r = 1, $fn = 64);
        square([a, h]);
    }

// Bookend with its flat face at x = 0 and the curve toward +x. The front
// and back edges are chamfered by hulling a slightly smaller full-depth
// profile with a shorter full-size one.
module bookend() {
    hull() {
        translate([0, END_D - END_C, 0]) rotate([90, 0, 0])
            linear_extrude(END_D - 2 * END_C) quarter(END_W, END_H);
        translate([0, END_D, 0]) rotate([90, 0, 0])
            linear_extrude(END_D) quarter(END_W - END_C, END_H - END_C);
    }
}

module model() {
    ey = D - 0.5 - END_D;                    // bookends sit toward the back
    translate([END_W + 0.02, ey, 0]) mirror([1, 0, 0]) bookend();
    translate([END_W + BW - 0.02, ey, 0]) bookend();
    for (i = [0 : len(BOOKS) - 1]) let(b = BOOKS[i])
        translate([END_W + xat(i) - (i > 0 ? 0.02 : 0), D - b[2], 0])
            book([mf(b[0]) + (i > 0 ? 0.02 : 0), b[1], b[2]], i % 2 == 1);
}

echo(str("books_bookends: ", W, " W x ", D, " D x ",
         max([for (b = BOOKS) b[1]]), " H in"));
figure() model();
