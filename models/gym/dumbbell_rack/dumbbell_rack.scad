include <../../../lib/figure.scad>
// @name: Dumbbell Rack

// Two-tier dumbbell rack, 60 x 30 x 30 in, front at y = 0. Three solid
// side frames (sloped front, 45° truss window) carry two stepped trays,
// each a short bridge between frames. A row of hex dumbbells lies front to
// back on each tray: heads sit flat on a hex face (sides lean 30°), and
// each handle is a short bridge between its heads.
L = 60;  D = 30;  H = 30;
PT = max(2.5, mf(1));          // frame thickness
TT = max(2, mf(1));            // tray thickness
LIP = 1.5;
T1 = [1, 15, 12];              // lower tray: y0, depth, top z
T2 = [15, 14.5, 26];           // upper tray
PX = [0, (L - PT) / 2, L - PT];

// heads across flats, per tier, light to heavy within each bay
F1 = [6, 6.4, 6.8, 7.2, 7.6, 8];
F2 = [3.8, 4.2, 4.6, 5, 5.4, 5.8];

module frame() {
    prof = [[0, 0], [D, 0], [D, H], [T2[0] - 1, H], [T1[0] + 2, T1[2] + 2], [0, T1[2] - 6]];
    translate([PT, 0, 0]) rotate([90, 0, 90]) difference() {
        hull() {
            translate([0, 0, 0.4]) linear_extrude(PT - 0.8) polygon(prof);
            linear_extrude(PT) offset(delta = -0.4) polygon(prof);
        }
        if (DETAILED) translate([0, 0, -1]) linear_extrude(PT + 2)
            polygon([[6, 3], [26, 3], [26, 6], [18, 14], [14, 14], [6, 6]]);
    }
}

module tray(t) {
    translate([0, t[0], t[2] - TT]) cbox([L, t[1], TT], c = 0.4);
    // front lip
    if (DETAILED) translate([0, t[0], t[2] - 0.5]) cbox([L, mf(1.2), LIP + 0.5], c = 0.3);
}

// Hex dumbbell along y, flat face down at z = 0, centred on y = 0.
module dumbbell(f, hl, hdl = 5) {
    R = f / sqrt(3);
    for (s = [-1, 1]) translate([0, s * (hdl / 2 + hl / 2), f / 2]) rotate([90, 0, 0]) hull() {
        cylinder(h = hl, r = R - 0.35, $fn = 6, center = true);
        cylinder(h = hl - 0.7, r = R, $fn = 6, center = true);
    }
    translate([0, 0, f / 2]) rotate([90, 0, 0]) cylinder(h = hdl + 1, d = max(1.4, mf(1)), center = true, $fn = 12);
}

module row(t, fs, lip) {
    bay = (L - 3 * PT) / 2;
    for (b = [0, 1], i = [0 : 2]) {
        f = fs[b * 3 + i];
        x = PT + b * (bay + PT) + bay * (i + 0.5) / 3;
        translate([x, t[0] + lip + (t[1] - lip) / 2, t[2] - 0.01])
            dumbbell(f, f > 6 ? 3.6 : 2.6, f > 6 ? 5 : 4.5);
    }
}

module model() {
    for (x = PX) translate([x, 0, 0]) frame();
    if (DETAILED) {
        tray(T1);  tray(T2);
        row(T1, F1, mf(1.2));
        row(T2, F2, mf(1.2));
    } else {
        tray(T1);  tray(T2);
        for (t = [T1, T2]) translate([PT, t[0] + 2, t[2] - 0.01]) cbox([L - 2 * PT, t[1] - 3, t == T1 ? 7 : 5]);
    }
}

figure() model();
