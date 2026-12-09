include <../../../lib/figure.scad>
// @name: Back Bar

// Back-bar cabinet, 96 W x 20 D x 36 H, with doors and drawers below a
// counter, and an open shelving unit on the counter up to 84 H (three bays,
// three openings each) stocked with rows of bottles and a few tumblers. The
// bottles are fused to their shelves and to the back panel. Printed on its
// back like the bookcase (shelves face up, no bridges). Real-world inches.
W = 96;  D = 20;  H_BASE = 36;  H = 84;
TOP_T  = 1.5;                       // counter
KICK_H = 3.5;  KICK_R = 1;
UD = 10;                            // shelving unit depth (back at y = D)
T  = mf(1);                         // shelving panels
BACK = mf(0.6);
BAYS = 3;  LEVELS = 3;

// ---- Case-goods helpers (as in dresser) ----
GD  = 0.8;
GAP = mg(0.5);
module pull(w, h = 1.6, d = 1) {
    hh = max(h, d + 0.4);
    rotate([90, 0, 90]) linear_extrude(w)
        polygon([[0.3, -0.3], [-d, d], [-d, hh - 0.3], [-d + 0.3, hh], [0.3, hh]]);
}
module bank_cut(x0, z0, w, h, yf) translate([x0, yf - 1, z0]) cube([w, 1 + GD, h]);
module bank(x0, z0, w, h, yf, cols, rows, pulls = "bar") {
    fw = (w - (cols + 1) * GAP) / cols;
    fh = (h - (rows + 1) * GAP) / rows;
    for (i = [0 : cols - 1], j = [0 : rows - 1]) {
        x = x0 + GAP + i * (fw + GAP);
        z = z0 + GAP + j * (fh + GAP);
        translate([x, yf, z]) cbox([fw, GD + 0.5, fh], bottom = false);
        if (pulls == "bar") {
            pw = min(fw * 0.4, 8);
            translate([x + (fw - pw) / 2, yf, z + fh / 2 - 0.8]) pull(pw);
        }
        if (pulls == "door") {
            pl = min(fh * 0.25, 12);
            px = i % 2 == 0 ? x + fw - 2.5 - mf(1.2) : x + 2.5;
            translate([px, yf, z + fh * 0.75 - pl / 2]) pull(mf(1.2), pl);
        }
    }
}
// ---------------------------------------------

// Bottle standing at (x, yc, z), filled back to the panel at y = yb so the
// part prints face up. kind 0 wine, 1 whiskey, 2 square gin, 3 tall liqueur.
module solid_back(t) hull() { children(); translate([0, t, 0]) scale([1, 0.01, 1]) children(); }
module bottle(x, z, yb, kind) {
    d  = [3, 3.4, 3.2, 2.8][kind];
    hb = [7.5, 6.5, 7, 8.5][kind];
    h  = [11.8, 10, 9.5, 12][kind];
    nd = mf(1.4);
    yc = yb - d / 2 - 0.2;
    translate([x, yc, z]) {
        solid_back(d / 2 + 0.4) {
            if (kind == 2) translate([-d / 2, -d / 2, 0]) cube([d, d, hb]);
            else cylinder(h = hb, d = d);
        }
        solid_back(d / 2 + 0.4)
            translate([0, 0, hb - 0.01]) cylinder(h = (d - nd) / 2, d1 = d, d2 = nd);
        solid_back(d / 2 + 0.4) cylinder(h = h, d = nd);
    }
}

module model() {
    // ---- Base cabinet ----
    yf = 1;
    difference() {
        union() {
            translate([KICK_R, yf + KICK_R, 0]) cbox([W - 2 * KICK_R, D - yf - KICK_R, KICK_H + 1]);
            translate([0, yf, KICK_H]) cbox([W, D - yf, H_BASE - TOP_T - KICK_H + 0.5]);
        }
        if (DETAILED) bank_cut(1, KICK_H + 0.5, W - 2, H_BASE - TOP_T - KICK_H - 1, yf);
    }
    translate([0, 0, H_BASE - TOP_T]) cbox([W, D, TOP_T]);
    if (DETAILED) {
        fz = KICK_H + 0.5;  fh = H_BASE - TOP_T - KICK_H - 1;
        bw = (W - 2) / 4;
        bank(1, fz, bw, fh, yf, 1, 1, "door");               // left door
        bank(1 + bw, fz, 2 * bw, fh, yf, 2, 3, "bar");       // centre drawers
        bank(1 + 3 * bw, fz, bw, fh, yf, 1, 1, "door");      // right door
    }
    // ---- Open shelving unit on the counter ----
    y0 = D - UD;
    zb = H_BASE - 0.01;
    UH = H - zb;
    ow = (W - (BAYS + 1) * T) / BAYS;
    oh = (UH - (LEVELS) * T) / LEVELS;       // shelves above the counter + top
    translate([0, y0, zb]) {
        for (i = [0 : BAYS]) translate([i * (ow + T), 0, 0]) cbox([T, UD, UH], bottom = false);
        translate([0, UD - BACK, 0]) cbox([W, BACK, UH], bottom = false);
        translate([0, 0, UH - T]) cbox([W, UD, T]);
        for (j = [1 : LEVELS - 1]) translate([T / 2, 0, j * (oh + T) - T])
            cbox([W - T, UD - BACK / 2, T]);
    }
    if (DETAILED) {
        // Bottles: a different mix on each shelf; tumblers on the middle bay.
        yb = D - BACK + 0.01;
        for (i = [0 : BAYS - 1], j = [0 : LEVELS - 1]) {
            x0 = (i + 1) * T + i * ow;
            z = zb + j * (oh + T);
            if (i == 1 && j == 0) {
                for (k = [0 : 4]) translate([x0 + 4 + k * 5.2, yb - 3.6, z])
                    difference() {
                        solid_back(3.9) ccyl(3.8, d = 3, bottom = false);
                        translate([0, 0, 3.3]) cylinder(h = 1, d = 1.6);
                    }
            } else {
                n = floor((ow - 2) / 3.8);
                for (k = [0 : n - 1])
                    bottle(x0 + 2 + (ow - 4) * (k + 0.5) / n, z, yb, (k * 3 + i + 2 * j) % 4);
            }
        }
    }
}

figure() lay_on_back(D) model();
