include <../../../lib/figure.scad>
// @name: Deciduous Tree (kit)
// @scales: 50 100
// @parts: trunk puff1 puff2 puff3

// Deciduous (broadleaf) tree kit, about 25 ft tall with a 15 ft canopy.
// Real-world inches, except the peg fit, which is in printed mm (same
// system as tree_evergreen).
//
// Parts:
//   trunk      base disc + trunk + a vertical post (peg) up the middle.
//   puff1..3   canopy "puffs" that slide down the post and stack. Each puff
//              is a cluster of faceted blobs; every blob is a sphere hulled
//              to a disc at the puff's flat bottom so the underside cones in
//              at 45°. Puffs 1-2 are cut flat on top (the next puff's flat
//              bottom sits there; its outer blobs start at the same level
//              and hide the cut) and have a
//              through-hole; puff3 is the rounded crown with a blind hole
//              (its ceiling is a short bridge) that caps the post.

// --- Peg fit (printed mm, NOT scaled) ---------------------------------------
POST_MM = max(2.4, 150 / SCALE);            // 3.0 at 1:50, 2.4 at 1:100
HOLE_MM = POST_MM + 2 * FIT_CLEARANCE;      // puff hole
POST_R  = mm2in(POST_MM) / 2;               // inches
HOLE_R  = mm2in(HOLE_MM) / 2;
FN_PEG  = 24;                               // same facets on post and hole
CAP_GAP = mm2in(0.5);                       // extra depth in the blind hole

// --- Overall (inches) -------------------------------------------------------
BASE_T  = mm2in(1.6);                       // base disc thickness
BASE_D  = max(72, mm2in(16));               // base disc diameter
TRUNK_D = max(14, mm2in(HOLE_MM + 2));      // trunk (shoulder for puff1)
TRUNK_Z = 90;                               // trunk top = puff1 bottom

FN = DETAILED ? 9 : 8;                      // blob facets (low-poly look)

// Puffs: [height (flat-top cut, 0 = none), blobs [[x, y, z, r], ...]] in
// puff-local coordinates (flat bottom at z = 0).
PUFFS = [
    [70, concat([[0, 0, 40, 52]],
        [for (i = [0 : 5]) let(a = i * 60 + 15, rr = 53 + (i % 2) * 4)
            [rr * cos(a), rr * sin(a), 34 + (i % 3) * 2, 33 + (i % 2) * 2]])],
    [66, concat([[0, 0, 36, 46]],
        [for (i = [0 : 5]) let(a = i * 60 + 45, rr = 50 + (i % 2) * 3)
            [rr * cos(a), rr * sin(a), 30 + (i % 3) * 2, 34 + (i % 2) * 2]])],
    [0, concat([[0, 0, 30, 40]],
        [for (i = [0 : 3]) let(a = i * 90 + 20)
            [32 * cos(a), 32 * sin(a), 24 + (i % 2) * 3, 26]])]
];
NP = len(PUFFS);
function pz(i) = i == 0 ? TRUNK_Z : pz(i - 1) + PUFFS[i - 1][0];   // puff bottom z
POST_IN = 30;                                    // post depth into the crown
POST_TOP = pz(NP - 1) + POST_IN;

module blob(p, r) {
    rb = max(r * sqrt(2) * 1.04 - p[2], r * 0.25);
    hull() {
        translate(p) rotate([0, 0, p[0] * 7 + p[1] * 3]) sphere(r = r, $fn = FN);
        translate([p[0], p[1], 0]) cylinder(h = 0.01, r = rb, $fn = FN);
    }
}

module puff(i) {
    h = PUFFS[i][0];
    difference() {
        intersection() {
            union() for (b = PUFFS[i][1]) blob([b[0], b[1], b[2]], b[3]);
            translate([-200, -200, 0]) cube([400, 400, h > 0 ? h : 200]);
        }
        if (h > 0) translate([0, 0, -1]) cylinder(h = h + 2, r = HOLE_R, $fn = FN_PEG);
        else translate([0, 0, -1]) cylinder(h = POST_IN + CAP_GAP + 1, r = HOLE_R, $fn = FN_PEG);
    }
}

module trunk() {
    ccyl(h = BASE_T, d = BASE_D, bottom = false);
    r0 = TRUNK_D / 2;
    translate([0, 0, BASE_T - 0.5]) {
        cylinder(h = TRUNK_Z - BASE_T + 0.5, r1 = r0 * 1.15, r2 = r0);
        cylinder(h = r0 * 0.5 + 0.5, r1 = r0 * 1.6 + 0.5, r2 = r0 * 1.1);   // root flare
    }
    translate([0, 0, TRUNK_Z - 0.5]) {
        cylinder(h = POST_TOP - TRUNK_Z + 0.5 - POST_R, r = POST_R, $fn = FN_PEG);
        // 45° cone tip so the post's top doesn't need the full hole depth
        translate([0, 0, POST_TOP - TRUNK_Z + 0.5 - POST_R - 0.01])
            cylinder(h = POST_R + 0.01, r1 = POST_R, r2 = 0, $fn = FN_PEG);
    }
}

module assembled() {
    color("SaddleBrown") trunk();
    for (i = [0 : NP - 1])
        color("ForestGreen") translate([0, 0, pz(i)]) puff(i);
}

// Sanity: each puff's centre-blob foot must land inside the flat top it
// sits on (the puff below's cut, or the trunk top for puff1).
for (i = [1 : NP - 1]) {
    c = PUFFS[i][1][0];  rb = c[3] * sqrt(2) * 1.04 - c[2];
    lo = PUFFS[i - 1][1][0];  cut = sqrt(pow(lo[3], 2) - pow(PUFFS[i - 1][0] - lo[2], 2));
    assert(rb < cut, str("puff", i + 1, " foot wider than puff", i, " top"));
    echo(str("puff", i + 1, ": foot r=", rb, " on puff", i, " top r=", cut));
}
echo(str("top z=", pz(NP - 1) + PUFFS[NP - 1][1][0][2] + PUFFS[NP - 1][1][0][3],
         " in; post ", POST_MM, " mm, hole ", HOLE_MM, " mm"));

figure()
    if (PART == "all") assembled();
    else if (PART == "trunk") trunk();
    else for (i = [0 : NP - 1]) if (PART == str("puff", i + 1)) puff(i);
