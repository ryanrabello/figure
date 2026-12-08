include <../../../lib/figure.scad>
// @name: Shipping Container
// @scales: 50 100 200

// 20 ft high-cube ISO container, 240 x 96 x 102. Doors at x = L.
// A frame of rails, corner posts and corner castings stands proud of the
// corrugated side, end and roof panels; the doors carry horizontal ribs,
// four locking bars with handles and hinge blocks.
L = 240;  W = 96;  H = 102;
IN_ = 0.8;          // panel inset behind the frame
CP = 6;             // corner post size
BR = 6;             // bottom rail height
TR = 5;             // top rail height
CW = 4;  CDP = 1.2; // corrugation groove width, depth
PITCH = 11;
G  = mg(0.8);
LB = mf(1.6);       // locking bar section

// Trapezoidal groove cutter: width w at the face, w - 2*d at depth d.
// The cutter runs along z from z0 to z1, opening toward -y.
module corr(w, d, z0, z1) hull() {
    translate([-w/2, -1, z0]) cube([w, 1.01, z1 - z0]);
    translate([-w/2 + d, -1, z0]) cube([w - 2*d, 1 + d, z1 - z0]);
}

module casting(x, y, z) translate([x, y, z]) difference() {
    cbox([7, 7, 4.5]);
    // oval apertures on the outward faces
    if (DETAILED) {
        translate([x == 0 ? -1 : 7 - 0.8, 2, 1.2]) cube([1.8, 3, 2]);
        translate([1.8, y == 0 ? -1 : 7 - 0.8, 1.2]) cube([3.4, 1.8, 2]);
    }
}

module body() difference() {
    union() {
        // panels (core)
        translate([IN_, IN_, 0]) cube([L - 2*IN_, W - 2*IN_, H - IN_]);
        // bottom rails / sills and top rails / headers (full extent)
        cbox([L, W, BR]);
        translate([0, 0, H - TR]) difference() {
            cbox([L, W, TR]);
            translate([CP, CP, TR - IN_]) cube([L - 2*CP, W - 2*CP, TR]);
        }
        // corner posts
        for (x = [0, L - CP], y = [0, W - CP]) translate([x, y, 0]) cbox([CP, CP, H]);
        // door-end header and sill are deeper
        translate([L - CP, 0, H - 10]) cbox([CP, W, 10]);
        translate([L - CP, 0, 0]) cbox([CP, W, 8]);
    }
    if (DETAILED) {
        // side corrugation, both long sides
        for (x = [CP + 6 : PITCH : L - CP - 6]) {
            translate([x, IN_, BR]) corr(CW, CDP, 0, H - TR - BR);
            translate([x, W - IN_, BR]) mirror([0, 1, 0]) corr(CW, CDP, 0, H - TR - BR);
        }
        // closed end corrugation (x = 0)
        for (y = [CP + 5 : PITCH : W - CP - 5])
            translate([IN_, y, BR]) rotate(-90) corr(CW, CDP, 0, H - TR - BR);
        // roof corrugation (shallow transverse grooves)
        for (x = [CP + 6 : PITCH : L - CP - 6])
            translate([x - CW/2, CP, H - IN_ - 0.6]) cube([CW, W - 2*CP, 1]);
        // door seam and horizontal door ribs
        translate([L - IN_ - 1, W/2 - G/2, 8]) cube([2, G, H - 18]);
        for (z = [20 : 16 : 84]) translate([L - IN_, CP, z])
            rotate([0, 45, 0]) translate([-0.8, 0, -0.8])
            cube([1.6, W - 2*CP, 1.6]);
    }
}

module doors() {
    for (y = [14, 36, 60, 82]) {
        translate([L - IN_ - 0.3, y - LB/2, 9]) cbox([LB + 0.3, LB, H - 20], bottom = false);
        // cam keepers top and bottom
        for (z = [8, H - 12]) translate([L - IN_ - 0.3, y - 1.5, z]) cbox([LB + 0.8, 3, 3.5]);
        // handle with a 45° underside
        hull() {
            translate([L - IN_, y - LB/2, 44]) cbox([LB + 2, LB, 1.6]);
            translate([L - IN_, y - LB/2, 42]) cube([0.5, LB, 3.6]);
        }
    }
    // hinge blocks
    for (y = [CP - 0.5, W - CP - 1.5], z = [16, 40, 64, 86])
        translate([L - IN_ - 0.3, y, z]) cbox([1.6, 2, 4]);
}

module model() {
    if (DETAILED) {
        body();
        doors();
        for (x = [0, L - 7], y = [0, W - 7], z = [0, H - 4.5]) casting(x, y, z);
    } else {
        cbox([L, W, H]);
    }
}

figure() model();
