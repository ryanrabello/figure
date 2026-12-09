include <../../../lib/figure.scad>
// @name: Outdoor Shower

// Poolside pole shower on a 40 in square slatted deck: a 3 in post 7 ft
// tall, an 18 in shower-head arm braced by a 45° strut, a rain head that
// narrows at 45° down onto the strut's end, and a mixing valve with a 45°
// underside. Nothing overhangs more than 45°.
D = [40, 40, 4];            // deck
P = 3;                      // post size
PY = 34;                    // post centre (y); the arm reaches toward y = 0
PH = 86;                    // post height above the deck
ARM = 20;                   // arm reach
AT = mf(2);                 // arm / strut thickness
HEAD = 8;                   // head diameter

module model() {
    // slatted deck
    difference() {
        cbox(D, bottom = false);
        if (DETAILED) for (x = [5 : 5 : D[0] - 4])
            translate([x - mg(1) / 2, -1, D[2] - mm2in(0.35)]) cube([mg(1), D[1] + 2, 1]);
    }
    translate([D[0] / 2, PY, D[2] - 0.01]) {
        // post on a base flange
        translate([-3, -3, 0]) cbox([6, 6, 1.5], bottom = false);
        translate([-P / 2, -P / 2, 0]) cbox([P, P, PH], bottom = false);
        // arm, from the post top toward -y
        za = PH - AT;
        translate([-AT / 2, -ARM, za]) cbox([AT, ARM + P / 2, AT], bottom = false);
        // 45° strut from the post up to the arm tip
        hull() {
            translate([-AT / 2, -P / 2, za - ARM + P / 2]) cube([AT, 0.01, AT]);
            translate([-AT / 2, -ARM, za - 0.01]) cube([AT, AT, 0.01]);
        }
        // rain head: narrows at 45° down to the strut tip
        translate([0, -ARM + AT / 2, za - (HEAD - AT) / 2]) cylinder(h = (HEAD - AT) / 2 + 0.01, d1 = AT, d2 = HEAD);
        translate([0, -ARM + AT / 2, za]) ccyl(h = AT * 0.6, d = HEAD, bottom = false);
        if (DETAILED) {
            // mixing valve with a 45° underside, and its lever
            translate([0, -P / 2, 42]) hull() {
                translate([-2, -2.5, 0]) cube([4, 2.6, 4]);
                translate([-2, 0, -2.5]) cube([4, 0.1, 0.1]);
            }
            translate([-0.8, -P / 2 - 2.4, 45.5]) cbox([1.6, 1.6, 4], c = 0.3, bottom = false);
            // foot-wash spigot
            translate([0, -P / 2, 16]) hull() {
                translate([-1.2, -2.5, 0]) cube([2.4, 2.6, 2.4]);
                translate([-1.2, 0, -2.5]) cube([2.4, 0.1, 0.1]);
            }
        }
    }
}

figure() model();
