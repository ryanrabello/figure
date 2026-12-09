include <../../../lib/figure.scad>
// @name: Cabana

// 10 x 10 ft poolside cabana on a low deck: four corner posts, a 45° hipped
// (pyramid) roof with flared eaves, and curtains tied back at every corner.
// Each side's two drapes sweep up from their tie-backs at 45° to meet under
// the valance, so the opening is a 45° pointed arch and the valance and
// eave line never bridge. The roof is hollow inside, a 45° pyramid, and the
// eaves flare out at 45°. Prints standing.
S = 120;                    // post-to-post outer size
POST = 4;                   // posts
CT = mf(2);                 // curtain thickness
HZ = 96;                    // top of the valance / wall line
EV = 8;                     // eave overhang (45° flare)
HEM = 2;                    // eave hem
DT = 2;                     // deck thickness
DO = 6;                     // deck overhang past the posts
DR = 22;                    // drape width at the floor
TB = [10, 32];              // tie-back: drape width, height
ZE = HZ + EV + HEM;         // eave top
APEX = ZE + S / 2 + EV;

module curtain2d() {
    polygon([[0, 0], [DR, 0], [TB[0], TB[1]], [S / 2, TB[1] + S / 2 - TB[0]],
             [S - TB[0], TB[1]], [S - DR, 0], [S, 0], [S, HZ], [0, HZ]]);
}

module side() {   // one side's curtains in the plane y = 0..CT
    g = mg(1);  d = mm2in(0.35);
    difference() {
        rotate([90, 0, 0]) mirror([0, 0, 1]) linear_extrude(CT) curtain2d();
        if (DETAILED) {
            // drape folds
            for (u = [4, 8.5, 13, 17, S - 17, S - 13, S - 8.5, S - 4])
                translate([u - g / 2, -1 + d, 2]) cube([g, 1, TB[1] - 4 - (u > S / 2 ? S - u : u) * 0.5]);
            // tie-back bands and the valance hem line
            for (u = [0, S - TB[0] - 2]) translate([u, -1 + d, TB[1] - 1]) cube([TB[0] + 2, 1, g]);
            translate([-1, -1 + d, HZ - 12]) cube([S + 2, 1, g]);
        }
    }
}

module model() {
    // deck
    translate([-DO, -DO, 0]) cbox([S + 2 * DO, S + 2 * DO, DT], bottom = false);
    translate([0, 0, DT - 0.01]) {
        // corner posts
        for (x = [0, S - POST], y = [0, S - POST]) translate([x, y, 0]) cbox([POST, POST, HZ + 1], bottom = false);
        // curtains on all four sides
        for (a = [0 : 90 : 270])
            translate([S / 2, S / 2, 0]) rotate(a) translate([-S / 2, -S / 2, 0]) side();
        // roof: 45° flared eaves and a 45° pyramid, hollow inside
        difference() {
            hull() {
                translate([0, 0, HZ - 0.01]) cube([S, S, 0.01]);
                translate([-EV, -EV, HZ + EV]) cube([S + 2 * EV, S + 2 * EV, HEM]);
                translate([S / 2 - 0.5, S / 2 - 0.5, APEX - 1]) cube([1, 1, 1]);
            }
            hull() {
                translate([CT, CT, HZ - 0.02]) cube([S - 2 * CT, S - 2 * CT, 0.01]);
                translate([S / 2 - 0.1, S / 2 - 0.1, HZ + S / 2 - CT - 0.2]) cube([0.2, 0.2, 0.01]);
            }
        }
        // finial
        if (DETAILED) translate([0, 0, 0]) {
            translate([S / 2, S / 2, APEX - 3]) ccyl(h = 7, d = 3);
            translate([S / 2, S / 2, APEX + 3]) sphere(d = 3.5, $fn = 16);
        }
    }
}

figure() model();
