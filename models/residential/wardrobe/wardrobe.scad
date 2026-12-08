include <../../../lib/figure.scad>
// @name: Wardrobe

// 40 x 24 x 72 two-door wardrobe with a full-width drawer below, a plinth
// and a cornice with a 45° underside.
W = 40;  D = 24;  H = 72;
CORN_H = 2;  CORN_O = 0.75;   // cornice height and overhang (45° below)
KICK_H = 3;  KICK_R = 0.75;
DRAWER_H = 9;

// ---- Case-goods helpers (shared by nightstand, dresser, wardrobe, desk) ----
GD  = 0.8;               // drawer-front recess depth
GAP = mg(0.5);           // gap between drawer fronts (>= 0.4 mm printed)

// Pull on a front face (plane y = 0), protruding toward -y: w along x,
// h along z, d out from the face. Its underside is a 45° bevel, so it
// prints without support whether it is a bar (w > h) or a handle (h > w).
module pull(w, h = 1.6, d = 1) {
    hh = max(h, d + 0.4);
    rotate([90, 0, 90]) linear_extrude(w)
        polygon([[0.3, -0.3], [-d, d], [-d, hh - 0.3], [-d + 0.3, hh], [0.3, hh]]);
}

// Recess cutter for a bank of fronts: region [x0, z0, w, h] on face y = yf.
module bank_cut(x0, z0, w, h, yf)
    translate([x0, yf - 1, z0]) cube([w, 1 + GD, h]);

// Fronts for the region, cols x rows, flush with the face, with GAP
// grooves between and around them. pulls: "bar" (centred), "door"
// (vertical handles next to the centre line, for two doors) or "none".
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
            px = i == 0 ? x + fw - 2.5 - mf(1.2) : x + 2.5;
            translate([px, yf, z + fh * 0.55 - pl / 2]) pull(mf(1.2), pl);
        }
    }
}
// ---------------------------------------------------------------------------

module model() {
    yf = CORN_O;                        // carcass front face
    bw = W - 2 * CORN_O;                // carcass width
    x0 = CORN_O + 1;  fw = bw - 2;      // fronts region
    z0 = KICK_H + 0.5;
    zt = H - CORN_H - 0.5;              // top of fronts region
    difference() {
        union() {
            translate([CORN_O + KICK_R, yf + KICK_R, 0])
                cbox([bw - 2 * KICK_R, D - yf - KICK_R, KICK_H + 1]);
            translate([CORN_O, yf, KICK_H]) cbox([bw, D - yf, H - KICK_H - CORN_H + 0.5]);
        }
        if (DETAILED) bank_cut(x0, z0, fw, zt - z0, yf);
    }
    // Cornice: hull from carcass size up to the overhanging top, 45° below.
    hull() {
        translate([CORN_O, yf, H - CORN_H - CORN_O]) cube([bw, D - yf, 0.01]);
        translate([0, 0, H - CORN_H]) cbox([W, D, CORN_H], bottom = false);
    }
    if (DETAILED) {
        bank(x0, z0, fw, DRAWER_H, yf, 1, 1);
        bank(x0, z0 + DRAWER_H - GAP, fw, zt - z0 - DRAWER_H + GAP, yf, 2, 1, "door");
    }
}

figure() model();
