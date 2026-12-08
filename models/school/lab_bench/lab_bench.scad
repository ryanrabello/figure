include <../../../lib/figure.scad>
// @name: Science Lab Bench

// 72 x 30 x 36 science lab bench: casework base with drawers and doors, an
// epoxy-resin top with a recessed sink (gooseneck faucet) at the right end,
// a service ledge along the back and gas-tap nubs. Front at y = 0.
W = 72;  D = 30;  H = 36;
T  = mf(1.25);            // top thickness
OV = 1.25;                // top overhang over the base (front and sides)
KICK = 4;                 // toe kick height
KD = 3;                   // toe kick depth
LEDGE_D = 4;  LEDGE_H = 4;   // service ledge at the back
SINK = [16, 13, 6];       // sink recess: width, depth, depth below the top
SINK_X = W - 8 - SINK[0];

// ---- Case-goods helpers (from residential/desk) ----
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
            pw = min(fw * 0.4, 6);
            translate([x + (fw - pw) / 2, yf, z + fh - 3]) pull(pw);
        }
        if (pulls == "door") {
            pl = min(fh * 0.25, 6);
            px = i == 0 ? x + fw - 2.5 - mf(1.2) : x + 2.5;
            translate([px, yf, z + fh - 3 - pl]) pull(mf(1.2), pl);
        }
    }
}
// ---------------------------------------------------------------------------

module gas_tap(x, y, zb) {
    // Vertical body with a nozzle angled up at 45° toward the front.
    translate([x, y, zb - 0.3]) ccyl(h = 4.3, d = mf(1.75));
    hull() {
        translate([x, y, zb + 2.5]) sphere(d = mf(1.2), $fn = 12);
        translate([x, y - 2, zb + 4.5]) sphere(d = mf(1.0), $fn = 12);
    }
    translate([x - 1.2, y - 0.3, zb + 3.2]) cbox([2.4, 0.9, mf(0.9)]);   // valve handle
}

module sink_cut() {
    // Sink bowl: chamfered pocket from the top.
    translate([SINK_X, 4, H - SINK[2]]) hull() {
        translate([3, 3, 0]) cube([SINK[0] - 6, SINK[1] - 6, 0.01]);
        translate([0, 0, SINK[2] - 1]) cube([SINK[0], SINK[1], 2]);
    }
    // Drain.
    translate([SINK_X + SINK[0] / 2, 4 + SINK[1] / 2, H - SINK[2] - 0.6]) cylinder(h = 1, d = 2.5);
}

module model() {
    zt = H - T;
    yf = OV;                       // casework front
    bw = W - 2 * OV;
    // Base casework with a 45° toe kick.
    difference() {
        hull() {
            translate([OV + KD, yf + KD, 0]) cbox([bw - 2 * KD, D - yf - KD - 0.5, KICK - KD + 0.5], bottom = false);
            translate([OV, yf, KICK]) cbox([bw, D - yf - 0.5, zt - KICK + 0.5], bottom = false);
        }
        if (DETAILED) {
            bank_cut(OV + 1, KICK + 1, 18, zt - KICK - 2, yf);
            bank_cut(OV + 20, KICK + 1, 26, zt - KICK - 2, yf);
            bank_cut(SINK_X - 2, KICK + 1, W - OV - 1 - SINK_X + 2, zt - KICK - 2, yf);
            sink_cut();
        }
    }
    if (DETAILED) {
        bank(OV + 1, KICK + 1, 18, zt - KICK - 2, yf, 1, 4);
        bank(OV + 20, KICK + 1, 26, zt - KICK - 2, yf, 2, 1, "door");
        bank(SINK_X - 2, KICK + 1, W - OV - 1 - SINK_X + 2, zt - KICK - 2, yf, 2, 1, "door");
    }
    // Resin top: the overhang is tapered at 45° underneath, with the sink
    // recess cut in at the right end.
    difference() {
        hull() {
            translate([0, 0, zt]) cbox([W, D, T]);
            translate([OV, OV, zt - OV]) cbox([W - 2 * OV, D - OV, T]);
        }
        if (DETAILED) {
            sink_cut();
            // Drip grooves on the drainboard left of the sink.
            for (i = [0 : 4]) translate([SINK_X - 12, 6 + i * 2.2, H - mm2in(0.3)]) cube([10, mg(0.8), 1]);
        }
    }
    // Service ledge along the back.
    translate([0, D - LEDGE_D, H - 0.5]) cbox([W, LEDGE_D, LEDGE_H + 0.5]);
    if (DETAILED) {
        // Gooseneck faucet on the ledge behind the sink: riser, then a spout
        // rising at 45° toward the front.
        fx = SINK_X + SINK[0] / 2;
        fz = H + LEDGE_H;
        translate([fx, D - LEDGE_D / 2, fz - 0.3]) ccyl(h = 8.3, d = mf(1.6));
        hull() {
            translate([fx, D - LEDGE_D / 2, fz + 7]) sphere(d = mf(1.6), $fn = 12);
            translate([fx, D - LEDGE_D / 2 - 6, fz + 13]) sphere(d = mf(1.4), $fn = 12);
        }
        // Gas taps on the ledge.
        for (x = [10, 30]) gas_tap(x, D - LEDGE_D / 2, fz);
    }
}

figure() model();
