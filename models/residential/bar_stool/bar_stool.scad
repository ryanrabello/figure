include <../../../lib/figure.scad>
// @name: Bar Stool
// @scales: 50 100

// Pedestal bar stool, 16 dia, 30 tall: round base, column, a footrest ring
// on four struts and a seat with a 45° flared underside. Every underside is
// 45° or steeper, so it prints upright without support.
SEAT_D = 16;  H = 30;  SEAT_T = 2;
BASE_D = 15;  BASE_T = 1.5;
COL_D  = mf(2.5);
RING_Z = 11;               // footrest top
RING_R = 6.5;              // footrest outer radius
RING_W = mf(1.6);          // footrest radial width (= height of its bevel)

module model() {
    rc = COL_D / 2;
    // Base disc with a cone up to the column.
    ccyl(BASE_T, d = BASE_D, bottom = false);
    cylinder(h = BASE_T + 4, r1 = 4.5, r2 = rc);
    // Column.
    cylinder(h = H - SEAT_T + 0.01, r = rc);
    // Seat with a 45° flare below.
    zs = H - SEAT_T;
    fl = SEAT_D / 2 - rc;
    translate([0, 0, zs - fl]) cylinder(h = fl + 0.01, r1 = rc, r2 = SEAT_D / 2);
    translate([0, 0, zs]) ccyl(SEAT_T, d = SEAT_D, bottom = false, c = DETAILED ? 0.6 : undef);
    if (DETAILED) {
        // Footrest ring: underside bevels 45° down toward the centre.
        ri = RING_R - RING_W;
        rt = RING_W;               // ring height
        rotate_extrude()
            polygon([[ri, RING_Z - rt], [RING_R, RING_Z - 0.01], [RING_R, RING_Z],
                     [ri, RING_Z]]);
        // Four struts from the column, 45° underside.
        for (a = [0 : 90 : 270]) rotate(a)
            translate([0, mf(1) / 2, 0]) rotate([90, 0, 0]) linear_extrude(mf(1))
                polygon([[rc - 0.3, RING_Z - rt - (ri - rc)], [ri + 0.3, RING_Z - rt + 0.6],
                         [ri + 0.3, RING_Z], [rc - 0.3, RING_Z]]);
    }
}

figure() model();
