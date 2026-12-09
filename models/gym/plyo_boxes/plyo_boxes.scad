include <../../../lib/figure.scad>
// @name: Plyo Boxes

// Three nested wooden plyometric boxes (24, 18 and 12 in tall), stacked
// largest at the bottom. Each has hand holes on every side: shallow
// pockets whose ceilings slope at 45°, so nothing overhangs.
BOXES = [[30, 24, 24], [24, 20, 18], [20, 16, 12]];   // x, y, height
HD = 1;                     // hand-hole depth
HW = 7;  HH = mg(2.2);      // hand-hole width and height

function zb(i) = i == 0 ? 0 : zb(i - 1) + BOXES[i - 1][2];

// Pocket cut into a face; a = rotation that turns +y into the inward
// direction. Width along the face, 45° ceiling going in.
module hand_hole(a, w = HW) {
    rotate(a)
    hull() {
        translate([-w / 2, -1, 0]) cube([w, 1.01, HH]);
        translate([-w / 2 + 0.5, 0, 0]) cube([w - 1, HD, HH - HD]);
    }
}

module box(i) {
    s = BOXES[i];
    translate([-s[0] / 2, -s[1] / 2, zb(i)]) difference() {
        cbox(s, c = 0.8, bottom = i == 0 ? false : true);
        if (DETAILED) {
            hz = s[2] * 0.72;
            // hand holes: front/back (y faces) and both ends (x faces)
            for (y = [0, s[1]]) translate([s[0] / 2, y, hz])
                hand_hole(y == 0 ? 0 : 180);
            for (x = [0, s[0]]) translate([x, s[1] / 2, hz])
                hand_hole(x == 0 ? -90 : 90, w = 6);
            // plywood panel seams: shallow vertical V grooves near corners
            g = mg(0.6);
            for (x = [2.5, s[0] - 2.5], y = [-0.01, s[1] - g * 0.7 + 0.01])
                translate([x - g / 2, y, 1.2]) cube([g, g * 0.7, s[2] - 2.4]);
        }
    }
}

module model() {
    for (i = [0 : len(BOXES) - 1]) box(i);
}

figure() model();
