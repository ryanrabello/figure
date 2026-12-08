include <../../../lib/figure.scad>
// @name: Shower Stall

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
// 36 x 36 shower stall: shower pan with a low curb, a solid back wall with
// the shower head, and glass side and front walls (shown as thin solid
// panels) with a door handle, real-world inches.
// x = width (36), y = depth (36, front / door at y = 0), z = height (78).
W  = 36;
D  = 36;
H  = 78;
CURB = 4;          // curb / pan rim height
PAN  = 1.5;        // pan floor height
RIM  = mf(2) + 2;  // curb width (carries the glass frame)
BW   = 3;          // back wall thickness
T    = mf(2);      // glass thickness (>= 0.8 mm printed)
CF   = 2.5;        // curb step left visible in front of the glass

module glass() {
    F = T + 2;     // frame member width
    S = 1;         // glass set back from the frame face
    // Starts inside the pan so the frame sits flush with the curb faces.
    translate([0, CF, 1]) {
        // Glass: front (door side) and both sides, set back inside the frame.
        translate([0, S, 0]) cbox([W, T, H - 1]);
        for (x = [S, W - S - T]) translate([x, 0, 0]) cbox([T, D - BW + 0.5 - CF, H - 1]);
        // Metal frame: corner posts, a top header and bottom sills.
        for (x = [0, W - F]) translate([x, 0, 0]) cbox([F, F, H - 1]);
        // Header: its underside tapers to the glass at 45 degrees.
        translate([0, 0, H - 1 - 2]) {
            hull() { cbox([W, F, 2]); translate([0, S, -1]) cube([W, T, 0.01]); }
            for (x = [0, W - F]) translate([x, 0, 0]) hull() {
                cbox([F, D - BW + 0.5 - CF, 2]);
                translate([x == 0 ? S : F - S - T, 0, -1]) cube([T, D - BW + 0.5 - CF, 0.01]);
            }
        }
        cbox([W, F, CURB + 0.5]);
        for (x = [0, W - F]) translate([x, 0, 0]) cbox([F, D - BW + 0.5 - CF, CURB + 0.5]);
    }
}

module shower_head() {
    x = W / 2; y = D - BW;
    // Arm: wedge out of the wall, its underside steeper than 45 degrees.
    hull() {
        translate([x - 1, y - 0.5, 64]) cube([2, 0.5, 8]);
        translate([x - 1, y - 4, 70]) cbox([2, 1.5, 2]);
    }
    // Head: an upside-down cone, its sides at 45 degrees.
    translate([x, y - 4, 68]) cylinder(h = 2.5, r1 = 1, r2 = 3.5);
    // Mixing valve: a 45 degree nub on the wall.
    hull() {
        translate([x - 2, y - 0.01, 38]) cube([4, 0.5, 4]);
        translate([x - 1, y - 1, 39]) cbox([2, 1.01, 2]);
    }
}

module model() {
    if (DETAILED) {
        difference() {
            union() {
                cbox([W, D, CURB]);                                // pan
                translate([0, D - BW, 0]) cbox([W, BW, H]);        // back wall
            }
            // Pan floor recessed inside the curb, with a drain.
            translate([RIM, CF + RIM, PAN]) cbox([W - 2 * RIM, D - BW - RIM - CF, 10], c = 1);
            translate([W / 2, (D - BW + CF) / 2 + 1, PAN - mg(0.5)]) cylinder(h = 1, d = 3);
            // Tile courses on the back wall's inner face.
            for (z = [16 : 12 : 74]) translate([RIM, D - BW, z]) mirror([0, 1, 0])
                rotate([0, 90, 0]) rotate([0, 0, 45]) translate([-0.45, -0.45, 0]) cube([0.9, 0.9, W - 2 * RIM]);
        }
        glass();
        shower_head();
        // Door: hinge-side seam bar and a vertical handle on the front glass.
        translate([0, CF + 1, 0]) {
            pull(W - 9, 34, mf(1.4), 12);
            pull(14, CURB + 4, mf(1.2), H - CURB - 9);
        }
    } else {
        // Abstract: pan plus four thin walls, open at the top.
        cbox([W, D, CURB]);
        translate([0, 0, CURB - 0.01]) difference() {
            cbox([W, D, H - CURB]);
            translate([T, T, -1]) cube([W - 2 * T, D - 2 * T, H]);
        }
    }
}

figure() model();
