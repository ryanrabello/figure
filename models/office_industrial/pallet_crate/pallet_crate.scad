include <../../../lib/figure.scad>
// @name: Pallet Crate
// @scales: 50 100

// Wooden crate on a pallet: plank grooves, square corner battens, top and
// bottom rails, a diagonal brace on each side and a framed lid. Raised
// battens have their lower edge bevelled at 45° so nothing hangs flat.
include <../pallet_empty/pallet.scad>

BT = DETAILED ? 1 : mg(1);      // batten thickness (proud of the planks)
BW = mf(3.5);                   // batten width
M  = 0.5 + BT;                  // plank box inset, battens stay on the pallet
CW = PALLET_W - 2 * M;          // plank box footprint
CD = PALLET_D - 2 * M;
CH = 32;                        // crate height (5.5 + 32 + lid rim 1 <= 40)
PL = 5.5;                       // plank width
GW = DETAILED ? 1 : mg(1);      // V-groove width at the surface

// A batten lying on a face: local x along the batten (length l), local y
// across it (width BW, centred), local z out of the face. The edge at -y is
// bevelled at 45° through the full thickness, so when the batten runs
// level or uphill that edge faces downwards at no more than 45°.
module batten(l) {
    c = min(0.4, BT / 3);
    rotate([90, 0, 90]) linear_extrude(l)
        polygon([[-BW / 2, -0.3], [BW / 2, -0.3], [BW / 2, BT - c],
                 [BW / 2 - c, BT], [-BW / 2 + BT, BT], [-BW / 2, 0]]);
}

// Map a face's 2D coordinates (u along the face, v up, w outward) onto
// face f: 0 = front (y = 0), 1 = right (x = CW), 2 = back, 3 = left.
module on_face(f) {
    if (f == 0) rotate([90, 0, 0]) children();
    if (f == 1) translate([CW, 0, 0]) rotate([90, 0, 90]) children();
    if (f == 2) translate([CW, CD, 0]) rotate([90, 0, 180]) children();
    if (f == 3) translate([0, CD, 0]) rotate([90, 0, -90]) children();
}
function face_w(f) = f % 2 == 0 ? CW : CD;

// Batten from (u1, v1) to (u2, v2) on a face (u2 > u1, v2 >= v1).
module face_batten(u1, v1, u2, v2) {
    a = atan2(v2 - v1, u2 - u1);
    translate([u1, v1, 0]) rotate([0, 0, a])
        batten(norm([u2 - u1, v2 - v1]));
}

// 45° V-groove along local x on a face, centred at height v.
module vgroove(l, v) {
    s = GW / sqrt(2);
    translate([0, v, 0]) rotate([45, 0, 0]) translate([0, -s / 2, -s / 2])
        cube([l, s, s]);
}

module crate() {
    // planked box
    difference() {
        cube([CW, CD, CH]);   // edges are hidden under battens and lid frame
        if (DETAILED) {
            for (f = [0 : 3]) on_face(f)
                for (v = [PL : PL : CH - PL / 2]) translate([-1, 0, 0]) vgroove(face_w(f) + 2, v);
            // lid planks run along y
            for (u = [PL : PL : CW - PL / 2])
                translate([u - GW / 2, -1, CH - GW / 2]) cube([GW, CD + 2, GW]);
        }
    }
    for (f = [0 : 3]) on_face(f) {
        w = face_w(f);
        // bottom and top rails (the top rail's bevelled edge faces down)
        face_batten(0, BW / 2, w, BW / 2);
        face_batten(0, CH - BW / 2, w, CH - BW / 2);
        // diagonal brace (rises left to right, between the rails)
        if (DETAILED) face_batten(BW / 2, BW / 2, w - BW / 2, CH - BW / 2);
    }
    // corner battens: square posts over each corner
    for (x = [-BT, CW - BW], y = [-BT, CD - BW])
        translate([x, y, 0]) cbox([BW + BT, BW + BT, CH], bottom = false);
    // lid frame
    translate([0, 0, CH - 0.01]) difference() {
        cbox([CW, CD, BT + 0.01], bottom = false);
        translate([BW, BW, -1]) cube([CW - 2 * BW, CD - 2 * BW, BT + 2]);
    }
    if (DETAILED)   // lid cross batten along x
        translate([0, CD / 2 - BW / 2, CH - 0.01]) cbox([CW, BW, BT + 0.01], bottom = false);
}

module model() {
    pallet();
    on_pallet() translate([M, M, 0]) crate();
}

figure() model();
