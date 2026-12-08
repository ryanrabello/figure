include <../../../lib/figure.scad>
// @name: Evergreen Tree (kit)
// @scales: 50 100
// @parts: trunk tier1 tier2 tier3 tier4 tier5

// Evergreen (conifer) tree kit, about 25 ft tall and 13 ft wide at the
// bottom tier. Real-world inches, except the peg fit, which is in printed mm.
//
// Parts:
//   trunk      base disc + short trunk + a vertical post (peg) up the middle.
//   tier1..5   branch tiers that slide down the post, largest first. Each is
//              a jagged star footprint extruded with scale < 1 (an inward-
//              leaning cone, so no overhangs), with a flat bottom and a
//              through-hole for the post. Tiers 1-4 are truncated to a flat
//              collar that the next tier's flat bottom rests on, so each
//              tier's skirt hangs out over the cone below it. Tier 5 tapers
//              to a narrow collar and the post's cone tip finishes the point.

// --- Peg fit (printed mm, NOT scaled) ---------------------------------------
POST_MM = max(2.4, 150 / SCALE);            // 3.0 at 1:50, 2.4 at 1:100
HOLE_MM = POST_MM + 2 * FIT_CLEARANCE;      // tier through-hole
WALL_MM = 1.2;                              // min wall around the hole
POST_R  = mm2in(POST_MM) / 2;               // inches
HOLE_R  = mm2in(HOLE_MM) / 2;
COLLAR_R = mm2in(HOLE_MM / 2 + WALL_MM);    // min solid radius at a tier top
FN_PEG  = 24;                               // same facets on post and hole

// --- Overall (inches) -------------------------------------------------------
H       = 300;                              // overall height (25 ft)
BASE_T  = mm2in(1.6);                       // base disc thickness
BASE_D  = max(84, mm2in(16));               // base disc diameter (7 ft)
TRUNK_D = max(16, mm2in(HOLE_MM + 2));      // visible trunk (shoulder for tier1)
TRUNK_Z = 48;                               // top of visible trunk = tier1 bottom
TIP_H   = mm2in(3);                         // post cone tip above the top tier

// Star footprint: N points, inner radius = K * outer radius.
N = DETAILED ? 12 : 10;
K = 0.74;

// Tiers: [outer radius R, height h, top scale s]. The last one is the top
// tier; its scale is set so its top is just a collar around the post.
TOP_Z = H - TIP_H;
TIERS_SPEC = [[78, 62, 0.42],
              [64, 56, 0.42],
              [50, 50, 0.42],
              [36, 44, 0.42],
              [22, 0,  0   ]];
NT = len(TIERS_SPEC);
// Bottom z of each tier (cumulative).
function tz(i) = i == 0 ? TRUNK_Z : tz(i - 1) + TIERS_SPEC[i - 1][1];
// Height and scale, with the top tier filled in and every collar wide enough.
function th(i) = i < NT - 1 ? TIERS_SPEC[i][1] : TOP_Z - tz(i);
function ts(i) = let(R = TIERS_SPEC[i][0])
    i < NT - 1 ? max(TIERS_SPEC[i][2], COLLAR_R / (K * R))
               : COLLAR_R / (K * R);

function star(R, n = N, k = K) =
    [for (j = [0 : 2 * n - 1]) let(a = j * 180 / n, r = (j % 2) ? k * R : R)
        [r * cos(a), r * sin(a)]];

// One tier at its own origin (flat bottom on z = 0).
module tier(i) {
    R = TIERS_SPEC[i][0];
    difference() {
        rotate(i * 180 / N)                 // stagger points between tiers
            linear_extrude(height = th(i), scale = ts(i))
                polygon(star(R));
        translate([0, 0, -1]) cylinder(h = th(i) + 2, r = HOLE_R, $fn = FN_PEG);
    }
}

module trunk() {
    ccyl(h = BASE_T, d = BASE_D, bottom = false);
    r0 = TRUNK_D / 2;
    translate([0, 0, BASE_T - 0.5]) {
        cylinder(h = TRUNK_Z - BASE_T + 0.5, r = r0);
        // Root flare (45°).
        cylinder(h = r0 * 0.5 + 0.5, r1 = r0 * 1.5 + 0.5, r2 = r0);
    }
    // Post: from the trunk top through every tier, then a cone tip.
    translate([0, 0, TRUNK_Z - 0.5]) {
        cylinder(h = TOP_Z - TRUNK_Z + 0.5, r = POST_R, $fn = FN_PEG);
        translate([0, 0, TOP_Z - TRUNK_Z + 0.5 - 0.01])
            cylinder(h = TIP_H + 0.01, r1 = POST_R, r2 = 0, $fn = FN_PEG);
    }
}

module assembled() {
    color("SaddleBrown") trunk();
    for (i = [0 : NT - 1])
        color("ForestGreen") translate([0, 0, tz(i)]) tier(i);
}

// Sanity: each upper tier's skirt must cover the collar it rests on.
for (i = [0 : NT - 2]) {
    assert(TIERS_SPEC[i + 1][0] * K > TIERS_SPEC[i][0] * ts(i),
           str("tier", i + 2, " skirt does not cover tier", i + 1, " collar"));
    echo(str("tier", i + 1, ": R=", TIERS_SPEC[i][0], " h=", th(i),
             " collar R=", TIERS_SPEC[i][0] * ts(i), " in; next skirt R=",
             TIERS_SPEC[i + 1][0]));
}
echo(str("top tier h=", th(NT - 1), " in; post ", POST_MM, " mm, hole ",
         HOLE_MM, " mm"));

figure()
    if (PART == "all") assembled();
    else if (PART == "trunk") trunk();
    else for (i = [0 : NT - 1]) if (PART == str("tier", i + 1)) tier(i);
