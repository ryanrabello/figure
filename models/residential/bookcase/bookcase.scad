include <../../../lib/figure.scad>
// @name: Bookcase

W = 36;  D = 12;  H = 72;
T      = mf(0.75);        // sides, shelves, top
BACK   = mf(0.25);        // back panel
BASE_H = 3;               // solid base below the first shelf
N      = 5;               // openings

OPEN_H = (H - BASE_H - T - (N - 1) * T) / N;   // clear height per opening

// Book heights per shelf (in), 0 = skipped slot. Widths are clamped to print.
BOOKS = [
    [9, 10, 8.5, 10, 9.5, 0, 0, 8, 9, 10.5],
    [10.5, 11, 10, 0, 0, 0, 9, 9.5, 8, 0],
    [8, 9, 9, 8.5, 10, 10, 0, 0, 0, 0],
    [0, 0, 11, 10.5, 9, 9.5, 10, 0, 7.5, 7.5],
    [10, 9, 0, 0, 0, 8.5, 9, 9.5, 10, 11],
];
BOOK_W = mf(3);
BOOK_D = 8.5;

module model() {
    if (!DETAILED) {
        cbox([W, D, H]);
    } else {
        // Built from chamfered panels so every visible edge is softened.
        for (x = [0, W - T]) translate([x, 0, 0]) cbox([T, D, H]);   // sides
        translate([0, D - BACK, 0]) cbox([W, BACK, H]);               // back
        cbox([W, D, BASE_H]);                                         // base
        translate([0, 0, H - T]) cbox([W, D, T]);                     // top
        for (i = [1 : N - 1])                                         // shelves
            translate([T - 0.5, 0.25, BASE_H + i * (OPEN_H + T) - T])
                cbox([W - 2 * T + 1, D - 0.25, T]);
        // Books standing on each shelf against the back panel.
        for (i = [0 : N - 1], j = [0 : len(BOOKS[i]) - 1])
            if (BOOKS[i][j] > 0 && BOOKS[i][j] < OPEN_H - 0.8)
                translate([T + 1 + j * BOOK_W,
                           D - BACK - BOOK_D + 0.1,
                           BASE_H + i * (OPEN_H + T) - 0.1])
                    cbox([BOOK_W, BOOK_D, BOOKS[i][j] + 0.1], c = 0.5, bottom = false);
    }
}

figure() model();
