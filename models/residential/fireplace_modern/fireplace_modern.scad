include <../../../lib/figure.scad>
// @name: Fireplace (Modern Linear)

// Linear gas fireplace wall, 72 W x 16 D x 96 H: a tall tiled surround with
// a long low firebox slot (stylized flames on a burner ridge), a recessed
// TV niche above, and a cantilevered hearth bench on a deep-set plinth so it
// looks like it floats. Printed on its back (front up), so the slot, niche
// and bench need no bridges. Real-world inches.
W = 72;  D = 16;  H = 96;
WALL_D  = 10;                         // surround depth (front at y = D - WALL_D)
BENCH_Z = 14;  BENCH_T = 4;           // hearth bench underside, thickness
PLINTH_R = 4;                         // plinth set back from the bench front
SLOT_W = 60;  SLOT_Z = 24;  SLOT_H = 13;  SLOT_DP = 5;
NICHE_W = 54;  NICHE_Z = 50;  NICHE_H = 32;  NICHE_DP = 2;
GV = 0.5;                             // tile seam V-groove depth

yf = D - WALL_D;                      // surround front face

module seam_h(z) translate([-1, yf, z]) rotate([45, 0, 0])
    cube([W + 2, GV * sqrt(2), GV * sqrt(2)]);
module seam_v(x, z0) translate([x, yf, z0]) rotate(45)
    translate([-GV / sqrt(2), -GV / sqrt(2), 0]) cube([GV * sqrt(2), GV * sqrt(2), H + 2 - z0]);

module model() {
    sx = (W - SLOT_W) / 2;
    nx = (W - NICHE_W) / 2;
    difference() {
        translate([0, yf, 0]) cbox([W, WALL_D, H]);
        // Firebox slot and TV niche.
        translate([sx, yf - 1, SLOT_Z]) cube([SLOT_W, SLOT_DP + 1, SLOT_H]);
        if (DETAILED) {
            translate([nx, yf - 1, NICHE_Z]) cube([NICHE_W, NICHE_DP + 1, NICHE_H]);
            // Large-format tile seams.
            for (z = [SLOT_Z + SLOT_H + 6, NICHE_Z + NICHE_H + 7]) seam_h(z);
            for (x = [W / 3, 2 * W / 3]) seam_v(x, SLOT_Z + SLOT_H + 6.13);
        }
    }
    // Floating hearth bench on a recessed plinth.
    translate([0, 0, BENCH_Z]) cbox([W, yf + 1, BENCH_T]);
    translate([1, PLINTH_R, 0]) cbox([W - 2, yf - PLINTH_R + 1, BENCH_Z + 1]);
    if (DETAILED) {
        // Burner ridge with a row of stylized flame tips on it.
        by = yf + SLOT_DP - 3;
        translate([sx + 2, by, SLOT_Z - 0.01]) cbox([SLOT_W - 4, 3.01, 1.8], bottom = false);
        fn = 11;  fw = (SLOT_W - 8) / fn;
        for (i = [0 : fn - 1])
            translate([sx + 4 + i * fw, by + 3.01, SLOT_Z + 1.7])
                rotate([90, 0, 0]) linear_extrude(2.2)
                polygon([[0.1 * fw, 0], [0.9 * fw, 0], [fw * 0.62, 4 + 1.25 * ((i * 7) % 3)], [fw * 0.48, 4 + 1.25 * ((i * 7) % 3)]]);
        // Glass-front trim lip framing the slot.
        difference() {
            translate([sx - 1.5, yf - 0.6, SLOT_Z - 1.5]) cbox([SLOT_W + 3, 1.6, SLOT_H + 3]);
            translate([sx, yf - 1, SLOT_Z]) cube([SLOT_W, SLOT_DP + 1, SLOT_H]);
        }
    }
}

figure() lay_on_back(D) model();
