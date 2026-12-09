include <../../../lib/figure.scad>
// @name: Glassware Set
// @scales: 50

// A small rimmed tray, 16 x 9.6, with three tumblers, two wine glasses, a
// flute and a martini glass. Stems are mf() thick; each bowl flares out from
// its stem at 45° (the martini bowl is a 45° cone), so it prints upright.
// Fits SHELF_ITEM_MAX_H x SHELF_ITEM_MAX_D. Real-world inches.
TW = 16;  TD = 9.6;  TT = mf(0.8);       // tray
RIM = mf(0.8);  RIM_H = 0.8;
STEM = mf(0.8);
WALL = mf(0.5);                        // dimple rim so mouths read as open

// Revolved solid from a [radius, z] profile, with a shallow mouth dimple.
module revolve(pts, mouth_r, h)
    difference() {
        rotate_extrude($fn = 32) polygon(concat([[0, 0]], pts, [[0, h]]));
        if (mouth_r > 0.3) translate([0, 0, h - 0.6]) cylinder(h = 1, r = mouth_r);
    }

module tumbler() let(r = 1.4, h = 3.6)
    revolve([[r - 0.2, 0], [r, 0.2], [r + 0.1, h - 0.15], [r, h]], r + 0.1 - WALL, h);

// Stemmed glass: foot disc, stem, 45° flare to the bowl, then the bowl
// (widest just above the flare, narrowing to the rim, so no overhang).
module stemmed(foot_r, stem_h, bowl_r, bowl_h, top_r) let(s = STEM / 2,
        z1 = 0.7 + stem_h, z2 = z1 + bowl_r - s, h = z2 + bowl_h)
    revolve([[foot_r - 0.2, 0], [foot_r, 0.2], [foot_r, 0.45], [foot_r - 0.25, 0.7],
             [s, 0.95], [s, z1], [bowl_r, z2], [bowl_r, z2 + bowl_h * 0.25],
             [top_r, h - 0.1], [top_r - 0.1, h]], top_r - WALL, h);

module wine()    stemmed(1.4, 3.6, 1.7, 3.0, 1.35);
module flute()   stemmed(1.2, 3.4, 1.2, 4.4, 1.05);
module martini() stemmed(1.4, 3.6, 2.1, 0.5, 2.1);

module model() {
    // Tray with a low gallery rim.
    difference() {
        cbox([TW, TD, TT + RIM_H], bottom = false);
        translate([RIM, RIM, TT]) cube([TW - 2 * RIM, TD - 2 * RIM, RIM_H + 1]);
    }
    z = TT - 0.01;
    for (x = [3.3, 6.3]) translate([x, 3.2, z]) tumbler();
    translate([9.5, 3.2, z]) wine();
    translate([12.6, 3.2, z]) flute();
    translate([4.6, 6.2, z]) tumbler();
    translate([7.9, 6.2, z]) wine();
    translate([12.3, 6.2, z]) martini();
}

figure() model();
