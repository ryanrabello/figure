// people_p3.scad: extra pose helpers for the people (dog walking, gym,
// pool, diving). Include AFTER figure.scad and people.scad.
//
// Same frame and proportions as people.scad: real-world inches, the figure
// faces -y, the top of the base disc is z = 0. The upper body (pelvis,
// chest, neck, head) can lean forward about the hip-joint centre hc; points
// on it are given in the upright reference frame relative to hc (shoulders
// at [+-8.4, 0, 20], neck base at [0, 0, 20]) and leaned with p3_up().

// A point on the upper body, leaned forward `lean` degrees about hc.
function p3_up(hc, lean, p) = rot_x(hc + p, lean, hc);
function p3_shoulder(hc, lean, s) = p3_up(hc, lean, [s * 8.4, 0, 20]);
function p3_neck(hc, lean) = p3_up(hc, lean, [0, 0, 20]);
// Head centre; tilt = the neck's angle from vertical (forward).
function p3_head(hc, lean, tilt) =
    p3_neck(hc, lean) + [0, -sin(tilt), cos(tilt)] * 10.4;

// Detailed pelvis + chest + neck + head, leaned about hc.
module p3_trunk(hc, lean = 0, tilt = undef) {
    t = is_undef(tilt) ? lean : tilt;
    translate(hc) rotate([lean, 0, 0]) {
        p_pelvis([0, 0, 0]);
        p_chest([0, 0, 7.5]);
    }
    p_head(p3_neck(hc, lean), p3_head(hc, lean, t));
}

// Abstract trunk: one capsule from the hips to the shoulders, neck, head.
module p3_trunk_abstract(hc, lean = 0, tilt = undef) {
    t = is_undef(tilt) ? lean : tilt;
    hull() {
        translate(hc) sphere(r = 6);
        translate(p3_up(hc, lean, [0, 0, 16])) sphere(r = 8.2);
    }
    seg(p3_neck(hc, lean), lerp(p3_neck(hc, lean), p3_head(hc, lean, t), 0.6),
        max(2.3, mf(0) / 2), max(2.3, mf(0) / 2));
    translate(p3_head(hc, lean, t)) sphere(r = 5);
}

// Leg for either detail level: detailed = p_leg, abstract = one thick
// tapered limb with a foot.
module p3_leg(hip, knee, ankle, detailed = DETAILED) {
    if (detailed) p_leg(hip, knee, ankle);
    else {
        seg(hip, knee, 3.4, 3.0);
        seg(knee, ankle, 3.0, 2.6);
        p_foot(ankle);
    }
}

// Arm for either detail level (abstract: a thicker single limb).
module p3_arm(sh, el, hand, detailed = DETAILED) {
    if (detailed) p_arm(sh, el, hand);
    else { seg(sh, el, 2.6, 2.4); seg(el, hand, 2.4, 2.2); }
}

// Clip everything to z >= 0 (base top, or the waterline).
module p3_clip() {
    intersection() {
        children();
        translate([-200, -200, 0]) cube([400, 400, 400]);
    }
}

// Children on a base disc: like on_base(), with the clip at the bed.
module p3_on_base(d = BASE_D) {
    base(d);
    p3_clip() translate([0, 0, BASE_T]) children();
}

// Barbell / dumbbell weight plate on an axis along x, flaring out from the
// bar at 45° (a cone hub) to radius r, then a thin band t and a 45° bevel
// of depth w on the outer face. dir = +1 flares toward +x. The cone keeps
// the plate's underside at 45°, so it grows from the bar without supports.
module p3_cone_plate(c, r, w, bar_r, dir = 1, t = 0.8) {
    L = r - bar_r * 0.9;
    translate(c) rotate([0, dir > 0 ? 90 : -90, 0]) {
        cylinder(h = L, r1 = bar_r * 0.9, r2 = r);
        translate([0, 0, L - 0.1]) cylinder(h = t + 0.2, r = r);
        translate([0, 0, L + t - 0.05]) cylinder(h = w + 0.05, r1 = r, r2 = r - w);
    }
}
