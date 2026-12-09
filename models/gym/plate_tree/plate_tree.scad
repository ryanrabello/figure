include <../../../lib/figure.scad>
// @name: Plate Tree

// Weight-plate tree, about 24 x 24 x 54 in: a square post on a base plate
// with horns on its front (-y) and back (+y) faces, each holding a stack
// of plates. Every plate hangs flat against the post and is a "teardrop":
// below its 45° tangent points the rim runs straight to a point, so the
// plate's underside never exceeds 45°. The tips of high stacks sit on a
// small 45° web from the post; the low 45 lb plates reach the base.
P = 4;  PH = 52;                  // post section and height
B = [24, 24, 2.5];                // base plate
// horns: [height, face (-1 front, +1 back), plate radius, thickness, count]
HORNS = [[14, -1, 8.85, 2.2, 2], [14, 1, 8.85, 2.2, 2],
         [34, -1, 6.2, 1.6, 2],   [34, 1, 7.0, 1.9, 2],
         [48.5, -1, 4.5, 1.2, 2]];

// One plate in the x-z plane, inner face at y = 0, extending to +y.
module plate(r, t, face = true) {
    k = 0.4;
    rotate([-90, 0, 0]) difference() {
        union() {
          if (face && DETAILED) ccyl(h = t, r = r, c = k);
          hull() {
            if (face && DETAILED) translate([0, 0, 0.7]) ccyl(h = t - 0.7, r = r, c = k, bottom = false);
            else ccyl(h = t, r = r, c = k);
            // outermost plate: the tip stays behind the face so its round
            // outline still reads
            z0 = face && DETAILED ? 0.7 : k;
            translate([-0.1, r * sqrt(2) + 0.3, z0]) cube([0.2, 0.2, t - k - z0]);
          }
        }
        if (DETAILED && face) {
            // raised rim: recess the face between rim and hub
            translate([0, 0, -1 + 0.35]) difference() {
                cylinder(h = 1, r = r - 1.2);
                cylinder(h = 2, r = max(2.2, r * 0.35), center = true);
            }
        }
    }
}

module horn(h, s, r, t, n) {
    ts = DETAILED ? n * t : max(n * t, mf(1));
    // mirror for the back face so plates always grow away from the post
    mirror([0, s > 0 ? 1 : 0, 0]) translate([0, -P / 2, h]) {
        if (DETAILED) for (i = [0 : n - 1]) translate([0, -(i + 1) * t, 0]) plate(r, t + 0.05, i == n - 1);
        else translate([0, -ts, 0]) plate(r, ts + 0.05);
        // horn tip beyond the plates
        translate([-1, -ts - 1.2, -1]) cbox([2, ts + 1.2 + 0.5, 2], c = 0.3);
        // 45° web under the stack's tip line
        zt = h - r * sqrt(2) - 0.4;
        if (zt > B[2] + 0.5) hull() {
            translate([-0.8, -ts + 0.3, -h + zt]) cube([mf(1.6), ts - 0.3 + 0.3, 0.1]);
            translate([-0.8, -0.1, -h + zt - ts]) cube([mf(1.6), 0.4, 0.1]);
        }
    }
}

module model() {
    translate([-B[0] / 2, -B[1] / 2, 0]) cbox(B, c = 0.6, bottom = false);
    translate([-P / 2, -P / 2, 0]) cbox([P, P, PH], c = 0.5, bottom = false);
    // top cap, 45° flare
    hull() {
        translate([-P / 2, -P / 2, PH - 1.2]) cube([P, P, 0.1]);
        translate([-P / 2 - 0.6, -P / 2 - 0.6, PH - 0.6]) cbox([P + 1.2, P + 1.2, 1.4], c = 0.4, bottom = false);
    }
    for (hh = HORNS) horn(hh[0], hh[1], hh[2], hh[3], hh[4]);
}

figure() model();
