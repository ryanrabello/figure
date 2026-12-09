include <../../../lib/figure.scad>
include <../../../lib/people.scad>
// @name: Wheelchair User
// @scales: 50 100

// Stylized, faceless adult seated in a stylized manual wheelchair, facing
// -y, hands on the big wheels. Big wheels are solid discs, the front casters
// small discs on forks, plus seat, backrest and footplates. Everything is
// fused into one solid on a thin base plate.
//
// Prints upright without supports: a 45° wedge under the seat narrows to
// a centre plate (it reads as the folding cross-brace), the footplates
// stand on the base, the knees bridge only a hair past the seat front, and
// the wheels sit slightly sunk into the plate so little of their round
// bottom overhangs.

SEAT_TOP = 19.5;               // top of the seat cushion
SEAT_HW  = 8.5;                // seat half-width
SEAT_FY  = -18;                // seat front edge (y)
SEAT_BY  = 0;                  // seat back edge / backrest front (y)
CUSHION  = 2;
WHEEL_R  = 12;
WHEEL_T  = mf(2.4);            // big-wheel (tire) thickness
WEB_T    = mf(0);              // dished centre of the wheel
WHEEL_X  = 7.9;                // inner face of each big wheel (x)
AXLE     = [0, -1.5, WHEEL_R - 1.5];     // y, z of the axle (sunk 1.5 in)
CASTER_R = 3;
CASTER_T = mf(1.2);
CASTER_Y = -20;
BRACE_T  = mf(1.6);            // centre plate thickness
BACK_T   = mf(1.5);            // backrest panel thickness
BACK_TOP = 36;
PLATE    = [-13.5 - WHEEL_T / 2, -25, 13.5 + WHEEL_T / 2, 11];  // base x0,y0,x1,y1

// Person sits with its seat plane on the cushion, back against the backrest.
P_OFF = [0, -4.6, SEAT_TOP];
function pp(p) = p + P_OFF;

module base_plate() {
    r = 3;
    hull() for (x = [PLATE[0] + r, PLATE[2] - r], y = [PLATE[1] + r, PLATE[3] - r])
        translate([x, y, 0]) ccyl(h = BASE_T, r = r, bottom = false);
}

module big_wheels() {
    for (s = [-1, 1])
        translate([s * (WHEEL_X + WHEEL_T / 2), AXLE[1], AXLE[2]])
        rotate([0, 90, 0]) {
            if (DETAILED && WHEEL_T - WEB_T > 0.2) {
                // Tire ring at full thickness around a thinner, dished web
                // set against the inner face.
                translate([0, 0, -WHEEL_T / 2])
                    rotate_extrude() translate([WHEEL_R - 1.6, 0])
                        square([1.6, WHEEL_T]);
                translate([0, 0, s * (WHEEL_T - WEB_T) / 2 * -1])
                    cylinder(h = WEB_T, r = WHEEL_R - 1.5, center = true);
            } else cylinder(h = WHEEL_T, r = WHEEL_R, center = true);
            // Hub.
            cylinder(h = WHEEL_T + (DETAILED ? 1.0 : 0), r = 2, center = true);
        }
}

module casters() {
    for (s = [-1, 1]) {
        x = s * (WHEEL_X + CASTER_T / 2);
        translate([x, CASTER_Y, CASTER_R - 0.5]) rotate([0, 90, 0])
            cylinder(h = CASTER_T, r = CASTER_R, center = true);
        // Fork / front frame tube from the seat front corner to the caster.
        seg([x, CASTER_Y, CASTER_R], [s * (SEAT_HW - 0.3), SEAT_FY + 1.2, SEAT_TOP - CUSHION],
            mf(0.6), mf(0.6));
    }
}

module seat() {
    // Cushion.
    translate([-SEAT_HW, SEAT_FY, SEAT_TOP - CUSHION])
        cube([2 * SEAT_HW, SEAT_BY - SEAT_FY, CUSHION]);
    // 45° wedge under the seat down to the centre plate, and the plate.
    drop = SEAT_HW - BRACE_T / 2;
    dep  = SEAT_BY + BACK_T - SEAT_FY;      // under the seat and backrest
    hull() {
        translate([-SEAT_HW, SEAT_FY, SEAT_TOP - CUSHION]) cube([2 * SEAT_HW, dep, 0.1]);
        translate([-BRACE_T / 2, SEAT_FY, SEAT_TOP - CUSHION - drop]) cube([BRACE_T, dep, 0.1]);
    }
    translate([-BRACE_T / 2, SEAT_FY, 0])
        cube([BRACE_T, dep, SEAT_TOP - CUSHION - drop + 0.1]);
}

module backrest() {
    translate([-SEAT_HW, SEAT_BY, SEAT_TOP - CUSHION])
        cbox([2 * SEAT_HW, BACK_T, BACK_TOP - SEAT_TOP + CUSHION], bottom = false);
    // Push-handle posts.
    for (s = [-1, 1])
        seg([s * (SEAT_HW - 0.6), SEAT_BY + BACK_T / 2, SEAT_TOP],
            [s * (SEAT_HW - 0.6), SEAT_BY + BACK_T / 2, BACK_TOP + 2.5],
            mf(0.7), mf(0.9));
}

module footplates() {
    fz = SEAT_TOP + SEAT_SOLE;          // top of the footplates
    for (s = [-1, 1]) {
        a = pp(seat_ankle(s));
        translate([s > 0 ? 0.5 : -7.5, a[1] - 7, 0])
            cbox([7, 11, fz], bottom = false);
    }
}

// Hand on the big wheel's top-front rim.
function hand(s) = [s * (WHEEL_X + WHEEL_T / 2), AXLE[1] - WHEEL_R * sin(35),
                    AXLE[2] + WHEEL_R * cos(35)];

module person() {
    translate(P_OFF) seated_clip() {
        if (DETAILED) seated_body(); else seated_body_abstract();
    }
    for (s = [-1, 1]) {
        sh = pp(seat_shoulder(s));
        el = sh + [s * 1.8, 2.5, -11];
        if (DETAILED) p_arm(sh, el, hand(s));
        else seg(sh + [-s * 1.5, 0, -1], hand(s), 2.4, 2.0);
    }
}

module model() {
  // Turned so the big wheel reads in the standard preview view.
  rotate(-35) {
    base_plate();
    translate([0, 0, BASE_T - 0.01]) intersection() {
        union() {
            big_wheels();
            casters();
            seat();
            backrest();
            footplates();
            person();
        }
        translate([-100, -100, 0]) cube([200, 200, 200]);
    }
  }
}

figure() model();
