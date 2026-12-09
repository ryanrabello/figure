include <../../../lib/figure.scad>
// @name: Concrete Barrier

// Jersey barrier, 120 long, standard 32 in profile: 24 in base with a 3 in
// vertical toe, a 55° slope up to 13 in, then an 84° face to a 6 in top.
// The profile is extruded along x; the ends are chamfered by hulling a
// slightly shrunk profile. At 1:50 two drainage scuppers with 45° roofs run
// through the base, and lifting recesses sit near the ends of the top.
L = 120;  H = 32;  BW = 24;  TW = 6;
K = 0.8;  // edge chamfer, inches

function profile(k = 0) = [
    [k, 0], [BW - k, 0],
    [BW - k, 3], [BW - 7 - k * 0.5, 13], [BW - 9 - k * 0.2, H - K - k],
    [BW - 9 - K - k, H - k], [9 + K + k, H - k],
    [9 + k * 0.2, H - K - k], [7 + k * 0.5, 13], [k, 3]];

module model() {
    difference() {
        hull() {
            translate([K, 0, 0]) rotate([90, 0, 90]) linear_extrude(L - 2 * K) polygon(profile());
            rotate([90, 0, 90]) linear_extrude(L) polygon(profile(K));
        }
        if (DETAILED) {
            // drainage scuppers through the base (y), roof at 45°
            for (x = [L * 0.25, L * 0.75]) translate([x, -1, 0])
                rotate([-90, 0, 0]) linear_extrude(BW + 2)
                    polygon([[-5, 1], [-5, -2.5], [0, -7.5], [5, -2.5], [5, 1]]);
            // lifting recesses in the top
            for (x = [14, L - 14]) translate([x, BW / 2, H - 1.5])
                hull() {
                    cube([6, 2, 0.01], center = true);
                    translate([0, 0, 2]) cube([8, 4, 0.01], center = true);
                }
        }
    }
}

figure() model();
