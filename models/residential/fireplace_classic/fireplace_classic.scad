include <../../../lib/figure.scad>
// @name: Fireplace (Classic Brick)

// Masonry fireplace, 60 W x 20 D x 54 H: a brick chimney breast with
// coursing grooves, a raised stone hearth, a firebox with 45° chamfered
// upper corners (short flat lintel bridge) holding a few logs, and a mantel
// shelf with a 45° cove underneath. Prints upright. Real-world inches.
W = 60;  H = 54;
HEARTH_D = 8;            // hearth projection in front of the breast
BODY_D   = 12;           // chimney breast depth
D = HEARTH_D + BODY_D;
HEARTH_H = 4;   HEARTH_X = 4;          // hearth slab height, side inset
FB_W = 32;  FB_H = 28;  FB_D = 9;      // firebox opening
FB_CH = 8;                             // 45° chamfer at the top corners
MANTEL_Z = 46;  MANTEL_T = 2.5;        // mantel shelf
MANTEL_P = 3.5;                        // mantel projection (front and sides)
COURSE = 4;  BRICK = 8;                // groove spacing (double courses)
GV = 0.5;                              // V-groove depth

yb = HEARTH_D;                         // breast front face
fx = (W - FB_W) / 2;

// Horizontal V-groove across the breast front at height z.
module hgroove(z)
    translate([-1, yb, z]) rotate([45, 0, 0])
        cube([W + 2, GV * sqrt(2), GV * sqrt(2)]);

// Vertical V-joint between z0 and z1, ends tapered at 45° (no ceilings).
module vjoint(x, z0, z1)
    hull() {
        translate([x, yb, z0 + GV]) rotate(45)
            translate([-GV / sqrt(2), -GV / sqrt(2), 0])
            cube([GV * sqrt(2), GV * sqrt(2), z1 - z0 - 2 * GV]);
        translate([x, yb, z0]) cube(0.01, center = true);
        translate([x, yb, z1]) cube(0.01, center = true);
    }

// Firebox cutter: walls straight up, then 45° corners to a flat lintel.
module firebox_cut()
    translate([fx, yb - 1, HEARTH_H]) rotate([-90, 0, 0])
        mirror([0, 1, 0]) linear_extrude(FB_D + 1)
        polygon([[0, -0.01], [FB_W, -0.01], [FB_W, FB_H - FB_CH],
                 [FB_W - FB_CH, FB_H], [FB_CH, FB_H], [0, FB_H - FB_CH]]);

// Octagonal log lying along x with a flat bottom face (45° flanks).
module log(l, d)
    rotate([0, 90, 0]) rotate(22.5) cylinder(h = l, d = d / cos(22.5), $fn = 8);

module model() {
    difference() {
        // Chimney breast.
        translate([0, yb, 0]) cbox([W, BODY_D, H]);
        firebox_cut();
        if (DETAILED) {
            mz = MANTEL_Z - MANTEL_P - 0.2;    // brick stops under the cove
            for (i = [1 : floor(mz / COURSE)]) {
                z = i * COURSE;
                hgroove(z);
                // Staggered head joints in the course below this groove.
                off = (i % 2) * BRICK / 2;
                for (x = [BRICK / 2 + off : BRICK : W - 2])
                    if (x < fx - 1 || x > fx + FB_W + 1 || z - COURSE > HEARTH_H + FB_H + 1)
                        vjoint(x, z - COURSE + GV, z - GV);
            }
        }
    }
    // Raised hearth slab, running back into the breast.
    difference() {
        translate([HEARTH_X, 0, 0]) cbox([W - 2 * HEARTH_X, HEARTH_D + 1, HEARTH_H]);
        firebox_cut();
    }
    // Mantel: 45° cove under the projection, then the shelf.
    hull() {
        translate([0, yb, MANTEL_Z - MANTEL_P - 0.2]) cube([W, BODY_D, 0.01]);
        translate([-MANTEL_P, yb - MANTEL_P, MANTEL_Z - 0.01])
            cube([W + 2 * MANTEL_P, BODY_D + MANTEL_P, 0.01]);
    }
    translate([-MANTEL_P, yb - MANTEL_P, MANTEL_Z])
        cbox([W + 2 * MANTEL_P, BODY_D + MANTEL_P, MANTEL_T], bottom = false);
    if (DETAILED) {
        // Stone border around the firebox, proud of the brick.
        difference() {
            translate([fx - 3, yb - 0.6, HEARTH_H - 0.01]) rotate([-90, 0, 0])
                mirror([0, 1, 0]) linear_extrude(1.6)
                polygon([[0, 0], [FB_W + 6, 0], [FB_W + 6, FB_H - FB_CH + 1.2],
                         [FB_W - FB_CH + 4.2, FB_H + 3], [FB_CH + 1.8, FB_H + 3],
                         [0, FB_H - FB_CH + 1.2]]);
            firebox_cut();
        }
        // Log pile: two logs on the firebox floor, one resting on them.
        ld = 4.5;
        for (y = [yb + 1.5, yb + 1.5 + ld - 0.3])
            translate([fx + 4, y, HEARTH_H - 0.1]) translate([0, ld / 2, ld / 2])
                log(FB_W - 8, ld);
        translate([fx + 6, yb + 1.5 + ld - 0.15, HEARTH_H + ld * 0.8]) translate([0, 0, ld / 2])
            log(FB_W - 12, ld);
    }
}

figure() model();
