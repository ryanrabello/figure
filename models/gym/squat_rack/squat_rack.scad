include <../../../lib/figure.scad>
// @name: Squat Rack

// Power rack, 48 x 48 x 90 in (front at y = 0), printed upright. Four
// 3 x 3 uprights on floor rails, a top frame whose spans are shortened by
// 45° knee braces (bridges of about 13 mm at 1:50), J-hooks with 45°
// undersides, and diamond adjustment holes. A loaded barbell rests on the
// floor inside the rack: its plates stand on the floor outside the rails
// (flat-filled below their 45° tangent points) and the bar bridges between
// them. Behind the rack, a plate-storage post holds a stack of plates.
W = 48;  D = 48;  H = 90;
U = max(3, mf(1));                 // upright section
KB = 8;                            // knee-brace leg
JZ = 56;                           // J-hook seat height
PR = 8.85;  PT = 2.2;  NP = 2;     // 45 lb plates
BD = max(1.6, mf(1));  SD = max(2, mf(1));
BY = D / 2;                        // barbell y
COL = 25.75;                       // inner collar offset from centre

// octagonal rod along x with a flat bottom
module xbar(x0, x1, z, d) translate([x0, BY, z]) rotate([0, 90, 0]) rotate(22.5)
    cylinder(h = x1 - x0, d = d / cos(22.5), $fn = 8);

// plate standing on the floor in the y-z plane, from x = 0 to x = t
module floor_plate(r, t, face) {
    k = r * sqrt(0.5);  f = face && DETAILED;
    difference() {
        hull() {
            translate([0, 0, r]) rotate([0, 90, 0]) ccyl(h = t, r = r, c = 0.4);
            translate([0.4, -k, 0]) cube([t - 0.8, 2 * k, 0.1]);
        }
        if (f) translate([t - 0.35, 0, r]) rotate([0, 90, 0]) difference() {
            cylinder(h = 1, r = r - 1.2);
            cylinder(h = 3, r = r * 0.35, center = true);
        }
    }
}

module half_barbell() {
    xc = W / 2;  ts = NP * PT;  x0 = xc + COL;
    for (i = [0 : NP - 1]) translate([x0 + i * PT - 0.05, BY, 0]) floor_plate(PR, PT + 0.1, i == NP - 1);
    xbar(x0 + ts, x0 + ts + 1.2, PR, 3.2);           // collar
    xbar(x0 - 0.1, x0 + ts + 3.2, PR, SD);            // sleeve
    xbar(xc - 0.1, x0 + 0.1, PR, BD);                 // shaft half
}

module barbell() {
    half_barbell();
    translate([W / 2, 0, 0]) mirror([1, 0, 0]) translate([-W / 2, 0, 0]) half_barbell();
}

module storage() {
    // floor plate behind the rack with a vertical post and a stack of plates
    translate([W / 2 - 11, D - 1, 0]) cbox([22, 23, 1.5], c = 0.4, bottom = false);
    for (i = [0 : 2]) translate([W / 2, D + 11, 1.5 + i * PT - 0.02]) ccyl(h = PT + 0.04, r = PR, c = 0.4, bottom = i == 0 ? true : true);
    translate([W / 2, D + 11, 0]) ccyl(h = 1.5 + 3 * PT + 5, d = 2.5, c = 0.4);
}

// knee brace growing in +x from an upright face at x = 0, centred on y = 0
module brace() {
    t = mf(1.6);
    hull() {
        translate([-0.3, -t / 2, H - U - KB]) cube([0.3, t, KB + 0.3]);
        translate([KB - 0.1, -t / 2, H - U - 0.1]) cube([0.1, t, 0.4]);
    }
}

module jhook() {
    // profile in (y, z), extruded across the upright's width
    rotate([90, 0, 90]) linear_extrude(U) offset(delta = -0.01)
        polygon([[0.3, JZ - 6.5], [-4.5, JZ - 1.5], [-4.5, JZ + 2], [-3.3, JZ + 2], [-3.3, JZ], [0.3, JZ]]);
}

module model() {
    // floor rails (sides) and rear floor crossbar
    // side rails run wide so the barbell's plates rest against them
    for (x = [W / 2 - COL, W / 2 + COL - U - 1.75]) translate([x, -4, 0]) cbox([U + 1.75, D + 8, 3], c = 0.5, bottom = false);
    translate([0, D - U, 0]) cbox([W, U, 3], c = 0.5, bottom = false);
    // uprights
    for (x = [0, W - U], y = [0, D - U]) difference() {
        translate([x, y, 0]) cbox([U, U, H], c = 0.5, bottom = false);
        if (DETAILED) for (z = [12 : 4 : H - U - KB - 2]) if (z < JZ - 7 || z > JZ + 3) for (face = [0, 1]) {
            // diamond holes on the front and back faces
            translate([x + U / 2, face == 0 ? y : y + U, z]) rotate([0, 45, 0]) cube([0.9, 1.2, 0.9], center = true);
        }
    }
    // top frame
    for (y = [0, D - U]) translate([0, y, H - U]) cbox([W, U, U], c = 0.5);
    for (x = [0, W - U]) translate([x, 0, H - U]) cbox([U, D, U], c = 0.5);
    // 45° knee braces under each top member end
    for (x = [0, W - U], y = [0, D - U]) {
        translate([x < W / 2 ? U : W - U, y + U / 2, 0]) mirror([x < W / 2 ? 0 : 1, 0, 0]) brace();
        translate([x + U / 2, y < D / 2 ? U : D - U, 0]) mirror([0, y < D / 2 ? 0 : 1, 0]) rotate(90) brace();
    }
    // J-hooks on the front uprights
    for (x = [0, W - U]) translate([x, 0, 0]) jhook();
    barbell();
    storage();
}

figure() model();
