include <../../../lib/figure.scad>
// @name: Server Rack

// 42U server cabinet, 24 wide x 42 deep x 84 tall, front door at y = 0.
// The perforated door is a mesh of crossing grooves inside a solid frame.
W = 24;  D = 42;  H = 84;
BASE = 2.5;
G  = mg(0.8);  GD = 0.7;
HD = mf(1.2);
FR = 3;             // door frame border
PITCH = 2.4;        // mesh pitch

// Horizontal V-groove (45° faces) across the front from x0 to x1 at z.
module hgroove(x0, x1, z, d = GD) {
    s = max(G, d) * sqrt(2);
    translate([x0, 0, z]) rotate([0, 90, 0]) rotate([0, 0, 45])
        translate([-s/2, -s/2, 0]) cube([s, s, x1 - x0]);
}

module model() {
    if (DETAILED) {
        difference() {
            cbox([W, D, H]);
            // plinth recess all round the front, 45° top
            hull() {
                translate([-1, -1, -1]) cube([W + 2, 2, BASE + 1]);
                translate([-1, -1, -1]) cube([W + 2, 1.01, BASE + 2]);
            }
            // door outline
            for (x = [0.9, W - 0.9]) translate([x - G/2, -1, BASE + 1]) cube([G, 1 + GD, H - BASE - 2]);
            hgroove(0.9, W - 0.9, H - 1.2);
            hgroove(0.9, W - 0.9, BASE + 1);
            // perforated mesh field
            nx = floor((W - 2*FR) / PITCH);
            x0 = (W - nx * PITCH) / 2;
            for (i = [0 : nx]) translate([x0 + i * PITCH - G/2, -1, BASE + FR + 1])
                cube([G, 1 + GD, H - BASE - 2*FR - 2]);
            nz = floor((H - BASE - 2*FR - 2) / PITCH);
            for (j = [0 : nz]) hgroove(x0, W - x0, BASE + FR + 1 + j * PITCH);
            // side panel seam
            for (x = [-1, W + 1 - GD - 1]) translate([x, D/2 - G/2, BASE + 2]) cube([1 + GD, G, H - BASE - 4]);
            // top vent slots
            for (j = [0 : 4]) translate([5, 10 + j * 4, H - GD]) cube([W - 10, G, 2]);
        }
        // swing handle on the door frame
        translate([W - 2.4, -HD, 38]) cbox([mf(1.2), HD + 0.5, 8]);
    } else {
        cbox([W, D, H]);
    }
}

figure() model();
