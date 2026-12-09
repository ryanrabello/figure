include <../../../lib/figure.scad>
// @name: Bottles (Bar Set)
// @scales: 50

// A row of five bar bottles fused at the base into one piece, for a
// bookcase opening or a back-bar shelf: a Bordeaux wine bottle, a round
// whiskey bottle, a square gin bottle, a sloped-shoulder Burgundy and a
// short liqueur bottle. Fits SHELF_ITEM_MAX_H x SHELF_ITEM_MAX_D (bottles
// are a touch shorter than real ones to fit). Necks are mf() or more; every
// shoulder narrows upward and every lip has a 45° underside. Real-world
// inches.
NECK = mf(1.3);

// Round bottle from a [radius, z] profile (bottom to top), lip on top.
module round_bottle(pts) {
    rotate_extrude($fn = 40) polygon(concat([[0, 0]], pts, [[0, pts[len(pts) - 1][1]]]));
}

// Profile: base chamfer, body, shoulder up to the neck, 45° lip.
function prof(r, hb, sh, h) = let(n = NECK / 2) [
    [r - 0.25, 0], [r, 0.25], [r, hb], [n, hb + sh],
    [n, h - 1.0], [n + 0.22, h - 0.78], [n + 0.22, h - 0.2], [n + 0.15, h]];

module wine()     round_bottle(prof(1.5, 6.6, 1.6, 10.8));
module whiskey()  round_bottle(prof(1.7, 5.8, 1.2, 9.2));
module burgundy() round_bottle(prof(1.6, 5.2, 3.0, 10.6));
module liqueur()  round_bottle(prof(1.3, 4.0, 1.1, 7.4));
module gin() {
    s = 3.1;  hb = 6.6;
    translate([-s / 2, -s / 2, 0]) cbox([s, s, hb], c = 0.35);
    // Shoulder: square to the neck, narrowing upward.
    hull() {
        translate([-s / 2 + 0.35, -s / 2 + 0.35, hb - 0.1]) cube([s - 0.7, s - 0.7, 0.1]);
        translate([0, 0, hb + 0.9]) cylinder(h = 0.01, d = NECK);
    }
    round_bottle([for (p = prof(NECK / 2, hb + 0.9, 0, 9.4)) if (p[1] >= hb + 0.9) p]);
    // Label: a shallow raised panel on the front.
    translate([-s / 2 + 0.5, -s / 2 - 0.2, 2]) cbox([s - 1, 0.4, 3], c = 0.15);
}

// [width, module index]; neighbours overlap 0.3 so the bodies fuse.
ITEMS = [[3.0, 0], [3.4, 1], [3.1, 2], [3.2, 3], [2.6, 4]];
function xat(i) = i == 0 ? ITEMS[0][0] / 2 : xat(i - 1) + (ITEMS[i - 1][0] + ITEMS[i][0]) / 2 - 0.3;

module model() {
    for (i = [0 : len(ITEMS) - 1]) translate([xat(i), 1.75, 0]) {
        k = ITEMS[i][1];
        if (k == 0) wine();
        if (k == 1) whiskey();
        if (k == 2) gin();
        if (k == 3) burgundy();
        if (k == 4) liqueur();
    }
    // Low fused foot strip under the row (behind the bottles' base chamfers).
    translate([1.2, 1.0, 0]) cbox([xat(len(ITEMS) - 1) - 1.2, 1.5, 0.6], bottom = false, c = 0.2);
}

echo(str("bottles_set: ", xat(len(ITEMS) - 1) + 1.3, " W x 3.5 D x 10.8 H in"));
figure() model();
