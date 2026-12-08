include <../../../lib/figure.scad>
// @name: Books (Row)
// @scales: 50

// A tight row of upright books, 16 wide, for one bookcase opening (fits
// SHELF_ITEM_MAX_H x SHELF_ITEM_MAX_D). Backs are flush so the row slides to
// the back panel; the fronts step in and out. Adjacent chamfered spines form
// V-grooves that read as separate books. Real-world inches.

// [spine thickness, height, depth] per book, left to right. Spines >= mf().
BOOKS = [
    [2.0, 9.0, 8.0], [1.7, 10.0, 8.5], [2.4, 8.5, 7.5], [1.8, 9.5, 8.0],
    [2.2, 7.5, 7.0], [1.6, 8.0, 7.0], [2.3, 10.0, 8.5], [2.0, 9.0, 7.5],
];
D = max([for (b = BOOKS) b[2]]);

function xat(i) = i == 0 ? 0 : xat(i - 1) + BOOKS[i - 1][0];
W = xat(len(BOOKS));

// Horizontal V-groove across a spine front (y = 0 of the book): 45° faces,
// 0.5 deep and 1 tall (0.5 mm printed, wider than mg()), so no bridging.
// The groove spans z .. z + 2 * GROOVE.
GROOVE = 0.5;
module groove(w, z)
    translate([-0.1, 0, z]) rotate([45, 0, 0])
        cube([w + 0.2, GROOVE * sqrt(2), GROOVE * sqrt(2)]);

module book(b, i) {
    difference() {
        cbox([b[0], b[2], b[1]], c = 0.5, bottom = false);
        // Every other book gets two decorative bands near top and bottom.
        if (i % 2 == 0)
            for (z = [1.2, b[1] - 2.2]) groove(b[0], z);
    }
}

module model() {
    for (i = [0 : len(BOOKS) - 1]) let(b = BOOKS[i])
        // 0.02 overlap so neighbours fuse into one solid.
        translate([xat(i) - (i > 0 ? 0.02 : 0), D - b[2], 0])
            book([mf(b[0]) + (i > 0 ? 0.02 : 0), b[1], b[2]], i);
}

echo(str("books_row: ", W, " W x ", D, " D x ", max([for (b = BOOKS) b[1]]), " H in"));
figure() model();
