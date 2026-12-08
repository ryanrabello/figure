include <../../../lib/figure.scad>
// @name: Motorcycle
// @scales: 50 100

// Standard / naked motorcycle, about 84 in long, 30 in wide at the bars and
// 44 in tall, on a thin base plate. Real-world inches. Length along x
// (front at +x).
//
// Built from side-profile slabs of different widths (wheels, engine, tank,
// seat, fenders, fork). The engine block runs down to the plate (like a
// skid plate on the ground), the seat rests on a 45° side panel and the rear
// fender, and the tail rises at 45°. Handlebar underside tapers at 45°.

R    = 12.5;              // wheel radius (25 in)
AX   = [-28, 29];         // axles (rear, front)
TW   = mf(5);             // tire width
PT   = mf(1.6);           // base plate thickness
PW   = max(18, mm2in(6)); // plate width
PL   = 90;                // plate length
SINK = 0.5;

module xz(h) {
    rotate([90, 0, 0]) linear_extrude(height = h, center = true) children();
}
module disc2d(c, r) {
    hull() {
        translate(c) circle(r = r);
        translate([c[0] - 0.414 * r, c[1] - r]) square([0.828 * r, 0.01]);
    }
}
module tube(a, b, d) { hull() { translate(a) circle(d = d); translate(b) circle(d = d); } }
// Fender over a wheel (axle c, inner radius r0 = tire radius, thickness t,
// width w), cut off at x offsets x0..x1 from the axle (vertical end cuts).
// Where the fender is wider than the tire its inner edges are chamfered at
// 45°, so the only downward faces rest on the tire.
module fender(c, x0, x1, r0, t, w) {
    k = (w - TW) / 2;
    function seg(a, b, ra, rb) = [ra * [cos(a), sin(a)], ra * [cos(b), sin(b)],
                                  rb * [cos(b), sin(b)], rb * [cos(a), sin(a)]];
    translate([c[0], 0, c[1]]) intersection() {
        union() for (a = [0 : 10 : 170]) hull() {
            xz(TW) polygon(seg(a, a + 10, r0 - 0.5, r0));
            xz(w) polygon(seg(a, a + 10, r0 + k, r0 + t));
        }
        translate([x0, -w, 0]) cube([x1 - x0, 2 * w, r0 + t + 1]);
    }
}

module bike() {
    // Wheels, with a diamond hub (45° underside) standing proud.
    for (x = AX) {
        xz(TW) disc2d([x, R], R);
        if (DETAILED) xz(TW + 2) translate([x, R]) rotate(45) square(6, center = true);
    }
    // Engine block, down to the ground.
    xz(12) polygon([[-8, 0], [8, 0], [14, 8], [15, 21], [-12, 22], [-14, 12]]);
    if (DETAILED)   // cylinder fins: a slightly wider band on the engine
        hull() {   // 45° chamfer under the wider band
            xz(14) polygon([[0, 10], [13, 10], [14, 20], [2, 20]]);
            translate([0, 0, -1]) xz(12) polygon([[0, 10], [13, 10], [14, 20], [2, 20]]);
        }
    // Side panel under the seat (45° underside) and swingarm area.
    xz(10) polygon([[-12, 13], [-6, 20], [-6, 28], [-27, 28]]);
    // Fuel tank.
    xz(12) polygon([[-8, 21], [14, 21], [19, 30], [12, 36], [-3, 35], [-8, 30]]);
    // Seat and tail: underside on the fender, tail rising at 45°.
    // (hulled with a narrower copy 2.5 in lower: 45° chamfer underneath)
    seat = [[-4, 29], [-4, 33.2], [-26, 33.5], [-37, 36], [-38, 35],
            [-29.5, 26.5], [-12, 26.5]];
    hull() { xz(10) polygon(seat); translate([0, 0, -2.5]) xz(5) polygon(seat); }
    // Rear fender (rests on the tire, as wide as the seat) and front fender.
    fender([AX[0], R], -12, 8, R, 2.5, 10);
    fender([AX[1], R], -9, 12, R, 2, 7);
    // Fork, head and headlight nacelle (45° underside).
    xz(7) tube([19, 32], [AX[1], R], mf(3));
    xz(8) polygon([[20, 26], [25, 31], [25, 35], [21, 37], [16, 35], [16, 30]]);
    // Bars: stem up from the head, then a 28 in bar with a 45° gusset.
    xz(4) tube([19, 34], [17, 40], mf(3));
    bw = 28; bt = mf(2);
    hull() {
        translate([17 - bt / 2, -bw / 2, 40 - bt / 2]) cube([bt, bw, bt]);
        translate([17 - bt / 2, -2, 40 - bt / 2 - (bw - 4) / 2]) cube([bt, 4, 0.01]);
    }
    // Exhaust: diamond-section pipe along the right side, rising toward the
    // back (its underside stays at 45°).
    if (DETAILED) {
        s = 3;
        hull() {
            translate([4, -7.5, 7]) rotate([45, 0, 0]) cube([0.01, s, s], center = true);
            translate([-34, -7.5, 17]) rotate([45, 0, 0]) cube([0.01, s, s], center = true);
        }
    }
}

module model() {
    translate([-PL / 2, -PW / 2, 0]) cbox([PL, PW, PT], bottom = false);
    translate([0, 0, PT - SINK]) bike();
}

figure() model();
