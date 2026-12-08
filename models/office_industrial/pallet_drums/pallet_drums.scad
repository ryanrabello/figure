include <../../../lib/figure.scad>
// @name: Pallet of Drums
// @scales: 50 100

// Four steel drums on a pallet, 2 x 2. A real 55-gallon drum (about 23 in
// x 35 in) does not fit: two across must fit the 40 in pallet width and the
// load must stay under RACK_LOAD_MAX_H, so these are about 19 in x 34 in.
// Chamfered rims, two rolling hoops with 45° bevels and a recessed lid
// with two bungs.
include <../pallet_empty/pallet.scad>

M   = 0.25;                             // inset from the pallet edge
G   = mg(1);                            // gap between drums
DD  = (PALLET_W - 2 * M - G) / 2;       // drum diameter (over the hoops)
DH  = RACK_LOAD_MAX_H - PALLET_H - 0.5; // drum height
HP  = DETAILED ? 0.6 : 0;               // hoop proud of the shell
RB  = DD / 2 - HP;                      // shell radius
RIM = mf(1.25);                         // lid rim width
LR  = DETAILED ? 0.8 : mg(1);           // lid recess depth

module drum() {
    difference() {
        ccyl(h = DH, r = RB);
        translate([0, 0, DH - LR]) cylinder(h = LR + 1, r = RB - RIM);
    }
    // bungs
    if (DETAILED) for (p = [[0.55, 0], [-0.55, 0.25]])
        translate([p[0] * (RB - RIM), p[1] * (RB - RIM), DH - LR - 0.01])
            ccyl(h = 0.6, d = 2.2, c = 0.2);
    // rolling hoops: bevel = proud height, so the underside is 45°
    if (HP > 0) for (z = [DH / 3, 2 * DH / 3])
        translate([0, 0, z - 1]) ccyl(h = 2, r = RB + HP, c = HP + 0.15);
}

module model() {
    pallet();
    on_pallet()
        for (x = [M + DD / 2, PALLET_W - M - DD / 2],
             y = [PALLET_D / 2 - (DD + G) / 2, PALLET_D / 2 + (DD + G) / 2])
            translate([x, y, 0]) drum();
}

figure() model();
