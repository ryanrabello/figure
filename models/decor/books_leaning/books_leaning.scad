include <../../../lib/figure.scad>
// @name: Books (Leaning)
// @scales: 50

// Three upright books with two more leaning against them at 20° from
// vertical, about 11 wide, for one bookcase opening (fits SHELF_ITEM_MAX_H x
// SHELF_ITEM_MAX_D). Backs are flush. The leaning books are sunk just below
// the shelf and clipped at z = 0, so they stand on a flat footprint, and
// their undersides lean only 20° past vertical (well inside 45°).
// Real-world inches.

LEAN = 20;                        // degrees from vertical

// [spine thickness, height, depth]. Spines >= mf().
UPRIGHT = [[1.6, 9.0, 8.0], [1.8, 10.0, 8.5], [1.6, 9.5, 7.5]];
LEANING = [[1.6, 8.5, 7.5], [1.6, 7.5, 7.0]];   // first rests on the uprights
OVERLAP = 0.3;                    // leaning book sinks into the upright to fuse
D = 8.5;

GROOVE = 0.5;                     // spine band: 45° V-groove, 1 tall
module groove(w, z)
    translate([-0.1, 0, z]) rotate([45, 0, 0])
        cube([w + 0.2, GROOVE * sqrt(2), GROOVE * sqrt(2)]);

module book(b, bands = false) {
    difference() {
        cbox([mf(b[0]), b[2], b[1]], c = 0.5, bottom = false);
        if (bands) for (z = [1.2, b[1] - 2.2]) groove(mf(b[0]), z);
    }
}

function sum(v, n) = n <= 0 ? 0 : sum(v, n - 1) + mf(v[n - 1][0]);
UW = sum(UPRIGHT, len(UPRIGHT));            // width of the upright group

// Leaning group, built upright in local coordinates with the pivot at the
// origin, then tilted left. Book i starts at local x = sum of the ones
// before it and is slid down its own axis until its whole bottom face is
// below the shelf, so clipping leaves a flat footprint.
function z0(i) = -sum(LEANING, i + 1) * tan(LEAN);
module leaning_local() {
    for (i = [0 : len(LEANING) - 1]) let(b = LEANING[i])
        translate([sum(LEANING, i) - (i > 0 ? 0.02 : 0), D - b[2], z0(i)])
            book([b[0] + (i > 0 ? 0.02 : 0), b[1], b[2]], bands = i == 0);
}
// World x of the first leaning book's top-left corner relative to the pivot.
TOP_DX = (LEANING[0][1] + z0(0)) * sin(LEAN);
PX = UW + TOP_DX - OVERLAP;

module model() {
    for (i = [0 : len(UPRIGHT)- 1]) let(b = UPRIGHT[i])
        translate([sum(UPRIGHT, i) - (i > 0 ? 0.02 : 0), D - b[2], 0])
            book([b[0] + (i > 0 ? 0.02 : 0), b[1], b[2]], bands = i != 1);
    intersection() {
        translate([PX, 0, 0]) rotate([0, -LEAN, 0]) leaning_local();
        translate([0, -1, 0]) cube([40, D + 2, 20]);
    }
}

echo(str("books_leaning: width about ",
         PX + sum(LEANING, len(LEANING)) / cos(LEAN), " in"));
figure() model();
