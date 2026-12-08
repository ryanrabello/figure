include <../../../lib/figure.scad>
// @name: Desk

// 48 x 24 x 30 desk: a three-drawer pedestal on the left, a panel leg on
// the right and a modesty panel at the back. The top bridges the knee space.
W = 48;  D = 24;  H = 30;
TOP_T = mf(1.25);
PED_W = 16;               // pedestal width
LEG_T = mf(1.5);          // right panel leg
INSET = 0.75;             // pedestal and leg inset from the top's front
KICK_H = 3;  KICK_R = 0.75;
MOD_T = mf(0.75);  MOD_H = 14;   // modesty panel thickness / drop below top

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
    yf = INSET;
    zt = H - TOP_T;
    fz = KICK_H + 0.5;
    fh = zt - fz - 0.5;
    // Pedestal.
    difference() {
        union() {
            translate([INSET + KICK_R, yf + KICK_R, 0])
                cbox([PED_W - INSET - 2 * KICK_R, D - yf - INSET - KICK_R, KICK_H + 1]);
            translate([INSET, yf, KICK_H]) cbox([PED_W - INSET, D - yf - INSET, zt - KICK_H + 0.5]);
        }
        if (DETAILED) bank_cut(INSET + 1, fz, PED_W - INSET - 2, fh, yf);
    }
    if (DETAILED) bank(INSET + 1, fz, PED_W - INSET - 2, fh, yf, 1, 3);
    // Right panel leg.
    translate([W - INSET - LEG_T, yf, 0]) cbox([LEG_T, D - yf - INSET, zt + 0.5]);
    // Modesty panel at the back between pedestal and leg.
    translate([PED_W - 0.5, D - INSET - 1.5 - MOD_T, zt - MOD_H])
        cbox([W - INSET - LEG_T - PED_W + 1, MOD_T, MOD_H + 0.5]);
    // Top.
    translate([0, 0, zt]) cbox([W, D, TOP_T]);
}

figure() model();
