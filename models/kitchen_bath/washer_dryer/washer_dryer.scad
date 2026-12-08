include <../../../lib/figure.scad>
// @name: Washer & Dryer

// ---- Front-face detailing (front face is the plane y = 0) ----------------
G  = mg(0.9);       // groove width (>= 0.4 mm printed)
GD = 1.0;           // groove depth
HD = mf(1.8);       // pull standoff from the face

// Horizontal V-groove at height z from x0 to x1: 45 degree faces, no bridging.
module hgroove(z, x0, x1) {
    s = max(G, GD) * sqrt(2);
    translate([x0, 0, z]) rotate([0, 90, 0]) rotate([0, 0, 45])
        translate([-s / 2, -s / 2, 0]) cube([s, s, x1 - x0]);
}

// Vertical groove at x from z0 to z1.
module vgroove(x, z0, z1) {
    translate([x - G / 2, -1, z0]) cube([G, GD + 1, z1 - z0]);
}

// Rectangular groove outline (a door or drawer front).
module outline(x0, z0, x1, z1) {
    hgroove(z0, x0 - G / 2, x1 + G / 2);
    hgroove(z1, x0 - G / 2, x1 + G / 2);
    vgroove(x0, z0, z1);
    vgroove(x1, z0, z1);
}

// Bar pull, w x h, lower-left corner at (x, z) on the face. Its top and
// bottom slope back to the face at 45 degrees, so it prints either way up.
module pull(x, z, w, h) {
    hull() {
        translate([x, -HD, z]) cbox([w, HD + 0.5, h]);
        translate([x, -0.01, z - HD]) cube([w, 0.5, h + 2 * HD]);
    }
}

// Shallow pocket in the face with 45 degree walls (oven window, display).
module pocket(x0, z0, x1, z1, d = 0.8) {
    hull() {
        translate([x0, -1, z0]) cube([x1 - x0, 1, z1 - z0]);
        translate([x0 + d, 0, z0 + d]) cube([x1 - x0 - 2 * d, d, z1 - z0 - 2 * d]);
    }
}

// Toe kick recess along the front, d deep and h high at the face. Its ceiling
// slopes back at 45 degrees, so there is no flat overhang.
module toe_kick(x0, x1, d = 3, h = 4) {
    translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(x1 - x0)
        polygon([[-1, -1], [d, -1], [d, h - d], [-1, h + 1]]);
}

// Countertop slab from x0, width w, over a body d deep whose face is y = 0.
// The top is at z1, t thick, and overhangs the face by oh; the underside of
// the overhang is chamfered at 45 degrees back to the face.
module counter(x0, w, d, z1, t = 1.5, oh = 1) {
    hull() {
        translate([x0, -oh, z1 - t]) cbox([w, d + oh, t]);
        translate([x0, 0, z1 - t - oh]) cube([w, d, 0.01]);
    }
}

// Cabinet front for one section from x0 to x0 + w, between z0 (top of the
// toe kick) and z1 (underside of the counter). kind:
//   "door1"  drawer over one door      "door2"  drawer over two doors
//   "sink2"  false front over two doors  "stack" three drawers
//   "doors"  two doors, no drawer (wall cabinets, pulls at the bottom)
M  = 2;    // frame margin around each front
DB = 6;    // drawer band height
module section_grooves(x0, w, z0, z1, kind) {
    x1 = x0 + w;
    top = (kind == "doors") ? z1 : z1 - DB;
    if (kind == "stack") {
        h = (z1 - z0) / 3;
        for (i = [0 : 2]) outline(x0 + M, z0 + i * h + M / 2 + (i == 0 ? M / 2 : 0),
                                  x1 - M, z0 + (i + 1) * h - M / 2 - (i == 2 ? M / 2 : 0));
    } else {
        if (kind != "doors") outline(x0 + M, top + M / 2, x1 - M, z1 - M);
        if (kind == "door1") outline(x0 + M, z0 + M, x1 - M, top - M / 2);
        else {
            mid = x0 + w / 2;
            outline(x0 + M, z0 + M, mid - M / 2, top - (kind == "doors" ? M : M / 2));
            outline(mid + M / 2, z0 + M, x1 - M, top - (kind == "doors" ? M : M / 2));
        }
    }
}
module section_pulls(x0, w, z0, z1, kind) {
    x1 = x0 + w;
    pw = mf(1.4);
    top = z1 - DB;
    if (kind == "stack") {
        h = (z1 - z0) / 3;
        for (i = [0 : 2]) pull(x0 + w / 2 - 3, z0 + (i + 0.5) * h - pw / 2, 6, pw);
    } else if (kind == "doors") {
        mid = x0 + w / 2;
        for (x = [mid - M / 2 - 2.5, mid + M / 2 + 2.5 - pw]) pull(x, z0 + M + 2, pw, 5);
    } else {
        if (kind != "sink2") pull(x0 + w / 2 - 3, top + DB / 2 - pw / 2, 6, pw);
        if (kind == "door1") pull(x1 - M - 2.5 - pw, top - M - 7, pw, 5);
        else {
            mid = x0 + w / 2;
            for (x = [mid - M / 2 - 2.5, mid + M / 2 + 2.5 - pw]) pull(x, top - M - 7, pw, 5);
        }
    }
}

// Cabinet run: sections = [[width, kind], ...] laid out from x0.
function _sx(s, i) = i == 0 ? 0 : _sx(s, i - 1) + s[i - 1][0];
module run_grooves(x0, sections, z0, z1) {
    for (i = [0 : len(sections) - 1])
        section_grooves(x0 + _sx(sections, i), sections[i][0], z0, z1, sections[i][1]);
}
module run_pulls(x0, sections, z0, z1) {
    for (i = [0 : len(sections) - 1])
        section_pulls(x0 + _sx(sections, i), sections[i][0], z0, z1, sections[i][1]);
}

// ---- Shared sink parts -----------------------------------------------------
// Rounded-rectangle basin cutter, wx by wy centred on (cx, cy), floor at z0.
// The floor edge is chamfered; the walls are vertical, so nothing overhangs.
module basin(cx, cy, wx, wy, z0, r = 3) {
    hull() for (x = [cx - wx / 2 + r, cx + wx / 2 - r], y = [cy - wy / 2 + r, cy + wy / 2 - r])
        translate([x, y, z0]) ccyl(h = 40, r = r, c = 2);
}

// Faucet on a deck at height z: a column at (x, y) and a spout that reaches
// toward -y with its underside at 45 degrees (no flat overhang), plus two
// handle nubs either side.
module faucet(x, y, z, h = 8, reach = 5, hs = 4) {
    t = mf(1.6);
    translate([x, y, z - 0.01]) ccyl(h = h, d = mf(2));
    hull() {
        translate([x - t / 2, y - 0.5, z + h - reach - t]) cube([t, 1, reach + t]);
        translate([x - t / 2, y - reach, z + h - t]) cbox([t, 1, t]);
    }
    for (dx = [-hs, hs]) translate([x + dx, y, z - 0.01]) ccyl(h = mf(2), d = mf(1.8));
}

// ---- Model -------------------------------------------------------------
// Side-by-side front-load washer (left) and dryer (right) on one plinth,
// real-world inches. Each unit is 27 x 30 x 39.
// x = width (55 with the gap), y = depth (30, front at y = 0),
// z = height (41 with the 2 in plinth).
UW = 27;           // unit width
D  = 30;
UH = 39;           // unit height
PL = 2;            // plinth height
GAP = mg(1);       // gap between the two units
W  = 2 * UW + GAP;
CP = 7;            // control panel band height

// V-groove ring on the front face, centred on (cx, cz): diameter d at the
// groove centre, w wide. Both walls are at 45 degrees, so nothing overhangs.
module vring(cx, cz, d, w = mg(1.2)) {
    r = d / 2; dp = w / 2 + 0.01;
    translate([cx, 0, cz]) rotate([-90, 0, 0]) translate([0, 0, -1]) difference() {
        cylinder(h = dp + 1, r1 = r + w / 2 + 1, r2 = r + w / 2 - dp);
        translate([0, 0, -0.01]) cylinder(h = dp + 1.02, r1 = r - w / 2 - 1, r2 = r - w / 2 + dp);
    }
}

// Round dish recess with 45 degree walls (the door glass).
module dish(cx, cz, d, dp = 1) {
    translate([cx, 0, cz]) rotate([-90, 0, 0]) translate([0, 0, -1])
        cylinder(h = dp + 1, r1 = d / 2 + 1, r2 = d / 2 - dp);
}

module unit(washer) {
    dz = 17;                      // door centre above the unit base
    difference() {
        cbox([UW, D, UH]);
        hgroove(UH - CP, -1, UW + 1);                 // control panel band
        hgroove(3, -1, UW + 1);                       // kick panel
        vring(UW / 2, dz, 20);                        // door ring
        dish(UW / 2, dz, 13, 1);                      // door glass
        pocket(UW / 2 - 4, UH - 5, UW / 2 + 4, UH - 2, 0.5);   // display
        vring(UW - 5, UH - CP / 2, 3.5);              // dial
        if (washer) outline(2.5, UH - CP + 1.5, 9, UH - 1.5); // detergent drawer
        else vring(4.5, UH - CP / 2, 2.5);            // second dial
    }
    // Door hinge nub and handle tab, both with 45 degree faces.
    pull(UW / 2 + 9.5, dz - 2.5, mf(1.4), 5);
}

module model() {
    if (DETAILED) {
        cbox([W, D, PL]);
        for (i = [0, 1]) translate([i * (UW + GAP), 0, PL - 0.01]) unit(i == 0);
    } else {
        cbox([W, D, PL]);
        for (i = [0, 1]) translate([i * (UW + GAP), 0, PL - 0.01]) cbox([UW, D, UH]);
    }
}

figure() model();
