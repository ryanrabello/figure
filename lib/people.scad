// people.scad: shared parts for the stylized, faceless people.
//
// Include AFTER figure.scad (it uses mf(), mm2in() and ccyl()):
//
//   include <../../../lib/figure.scad>
//   include <../../../lib/people.scad>
//
// Everything is in real-world inches. Figures face -y, x is the figure's
// left/right, and body parts are placed with the top of the base disc at
// z = 0 (on_base() lifts them onto the disc). The reference adult is the
// 5'9" (69 in) standing person; k scales a part's size (k = 1 adult).

BASE_T = mf(0);                   // base disc thickness (0.8 mm printed)
BASE_D = max(22, mm2in(4));       // base disc diameter, in

// Reference adult joints (standing, base top at z = 0). s = -1 / 1 side.
ADULT_H = 69;
function hip_pt(s)      = [s * 3.4, 0, 34];
function ankle_pt(s)    = [s * 3.6, 0, 3];
function shoulder_pt(s) = [s * 8.4, 0, 54];
function hand_pt(s)     = [s * 8.5, -0.5, 32];
WAIST_Z = 41.5;
NECK_Z  = 54;
HEAD_R  = 4.6;

// Rotate point p about the x axis through c by a degrees (positive a tips
// points above c toward -y, i.e. a forward lean).
function rot_x(p, a, c = [0, 0, 0]) =
    let(q = p - c)
    c + [q[0], q[1] * cos(a) - q[2] * sin(a), q[1] * sin(a) + q[2] * cos(a)];
function lerp(a, b, t) = a + (b - a) * t;

// Rounded limb: hull of two spheres (a, b centres; ra, rb radii). Radii are
// clamped so the limb never prints thinner than the minimum feature.
module seg(a, b, ra, rb) {
    hull() {
        translate(a) sphere(r = max(ra, mf(0) / 2));
        translate(b) sphere(r = max(rb, mf(0) / 2));
    }
}

// Thin round base disc.
module base(d = BASE_D) { ccyl(h = BASE_T, d = d, bottom = false); }

// Base disc plus children lifted onto it. Anything that dips below the disc
// top is clipped into the disc, so the bottom stays flat.
module on_base(d = BASE_D) {
    base(d);
    intersection() {
        translate([0, 0, BASE_T]) children();
        translate([-100, -100, 0]) cube([200, 200, 200]);
    }
}

// ---------------------------------------------------------------------------
// Detailed (1:50) body parts.

// Foot pointing -y from the ankle (sole ends up just below the ankle's base).
module p_foot(ankle, k = 1) {
    s = sign(ankle[0]) == 0 ? 1 : sign(ankle[0]);
    seg(ankle + [s * 0.15 * k, -0.9 * k, -1.6 * k],
        ankle + [s * 0.35 * k, -4.6 * k, -2.1 * k], 1.93 * k, 1.6 * k);
}

// Leg from hip to ankle through the knee, with the foot.
module p_leg(hip, knee, ankle, k = 1, foot = true) {
    seg(hip, knee, 3.2 * k, 2.7 * k);
    seg(knee, ankle, 2.7 * k, 2.2 * k);
    if (foot) p_foot(ankle, k);
}

// Straight standing leg (knee halfway).
module p_leg_straight(hip, ankle, k = 1) {
    p_leg(hip, lerp(hip, ankle, 0.5), ankle, k);
}

// Pelvis around the hip-joint centre c (between the hips). It tapers down
// into the legs so its underside stays under 45°.
module p_pelvis(c, k = 1) {
    hull() for (s = [-1, 1]) {
        translate(c + [s * 4.2, 0, 3] * k) sphere(r = 4.0 * k);
        translate(c + [s * 3.4, 0, -5] * k) sphere(r = 3.2 * k);
    }
}

// Chest from the waist point w up to the shoulders: narrow waist widening
// to the shoulders. lean tips it forward about the waist.
module p_chest(w, k = 1, lean = 0) {
    translate(w) rotate([lean, 0, 0])
    hull() for (s = [-1, 1]) {
        translate([s * 3.9, 0, 0] * k) sphere(r = 3.9 * k);
        translate([s * 6.0, 0, 12.5] * k) sphere(r = 3.4 * k);
    }
}

// Arm: shoulder -> elbow -> hand.
module p_arm(sh, el, hand, k = 1) {
    seg(sh, el, 2.2 * k, 2.0 * k);
    seg(el, hand, 2.0 * k, 1.8 * k);
}

// Tuck a hand (or any limb end) into the body: a short taper from the hand
// down-inward to point t inside the body, steep enough (>= 45°) to print.
// Keeps a free-hanging hand from starting as an island in mid-air.
module p_tuck(hand, t, k = 1) { seg(hand, t, 1.8 * k, 1.0 * k); }

// Neck from n (base of neck) to the head centre h, and a faceless head.
module p_head(n, h, r = HEAD_R, k = 1) {
    seg(n, lerp(n, h, 0.6), 2.3 * k, 2.3 * k);
    translate(h) sphere(r = r);
}

// A standing person, detailed: the reference adult scaled by k, with its
// own head radius (children get a bigger head for their size). arms =
// [left, right] picks which hanging arms to draw, so a pose can replace one.
// legs > 1 thickens the legs (sturdier toddler legs).
module standing_body(k = 1, head_r = HEAD_R, arms = [true, true], legs = 1) {
    for (s = [-1, 1]) p_leg_straight(hip_pt(s) * k, ankle_pt(s) * k, k * legs);
    p_pelvis([0, 0, 34] * k, k);
    p_chest([0, 0, WAIST_Z] * k, k);
    for (s = [-1, 1]) if (arms[(s + 1) / 2]) {
        p_arm(shoulder_pt(s) * k, lerp(shoulder_pt(s), hand_pt(s), 0.5) * k,
              hand_pt(s) * k, k);
        // Hands rest against the thighs, so they do not start as mid-air
        // islands.
        p_tuck(hand_pt(s) * k, [s * 6.0, -0.5, 28.5] * k, k);
    }
    translate([0, 0, NECK_Z * k]) cylinder(h = 8 * k, r = max(2.3 * k, mf(0) / 2));
    translate([0, 0, head_z(k, head_r)]) sphere(r = head_r);
}
function head_z(k = 1, head_r = HEAD_R) = (NECK_Z + 5.8) * k + head_r;

// The reference standing adult, detailed.
module adult_standing() { standing_body(); }

// ---------------------------------------------------------------------------
// Abstract (1:100 / 1:200) parts: a capsule body with a head on a neck.

// Capsule from a bottom disc (radius rb at z0) up to a ball (radius rt at
// centre top). Its sides stay well under 45°.
module p_capsule(bot, top, rb, rt) {
    hull() {
        translate(bot - [0, 0, 0.5]) cylinder(h = 1.5, r = rb);
        translate(top) sphere(r = rt);
    }
}

// The reference standing adult, abstract. h = total height.
module adult_abstract(h = ADULT_H, k = 1) {
    p_capsule([0, 0, 0], [0, 0, 50 * k], 6.5 * k, 8.5 * k);
    translate([0, 0, 54 * k]) cylinder(h = 8 * k, r = max(2.3 * k, mf(0) / 2));
    translate([0, 0, h - 5 * k]) sphere(r = 5 * k);
}

// ---------------------------------------------------------------------------
// Seated adult (sitting person, wheelchair user). Seated frame: the flat
// underside of the buttocks and thighs is the seat plane z = 0, the figure
// faces -y and its lower legs hang in front with flat soles at SEAT_SOLE,
// so the feet reach the floor from an 18 in seat. Butt-to-knee is about
// 24 in. The torso leans forward SEAT_LEAN and the shins slant back, so the
// figure can also print tilted back up to about 48° (see person_sitting).
// Arms are left to each model.

SEAT_SOLE   = -17.75;            // soles below the seat plane
SEAT_LEAN   = 6;                 // torso forward lean, deg
SEAT_W      = [0, 1, 11.5];      // waist pivot
SEAT_HIP_Z  = 3.0;               // thigh centre height above the seat
SEAT_KNEE_Y = -16.5;
SEAT_ANK    = [3.9, -12.4, SEAT_SOLE + 3];   // right ankle (x mirrored)
function seat_lean(p) = rot_x(p, SEAT_LEAN, SEAT_W);
function seat_shoulder(s) = seat_lean([s * 8.4, 1, 24]);
function seat_ankle(s) = [s * SEAT_ANK[0], SEAT_ANK[1], SEAT_ANK[2]];
SEAT_NECK = seat_lean([0, 1, 24]);
SEAT_HEAD = SEAT_NECK + [0, -sin(SEAT_LEAN + 4), cos(SEAT_LEAN + 4)] * 10.4;

module seated_legs() {
    for (s = [-1, 1]) {
        hip  = [s * 3.6, 0, SEAT_HIP_Z];
        knee = [s * 3.9, SEAT_KNEE_Y, SEAT_HIP_Z];
        seg(hip, knee, 3.4, 2.9);                 // thigh
        seg(knee, seat_ankle(s), 2.7, 2.2);       // shin, slanted back
        p_foot(seat_ankle(s));
    }
}

// Pelvis; its back leans forward a little like the torso.
module seated_pelvis() {
    hull() for (s = [-1, 1]) {
        translate([s * 4.2, 1.3, 5.5]) sphere(r = 4.0);
        translate([s * 4.0, 2.3, 2.8]) sphere(r = 3.4);
    }
}

// Chest spheres (waist pair, shoulder pair), leaned like p_chest().
module seated_chest_spheres() {
    translate(SEAT_W) rotate([SEAT_LEAN, 0, 0]) for (s = [-1, 1]) {
        translate([s * 3.9, 0, 0]) sphere(r = 3.9);
        translate([s * 6.0, 0, 12.5]) sphere(r = 3.4);
    }
}

// Seated body without arms, detailed: legs, pelvis, chest, neck and head.
// The waist crease is filled at the back so the lower back has no undercut.
module seated_body() {
    seated_legs();
    seated_pelvis();
    intersection() {
        hull() { seated_pelvis(); seated_chest_spheres(); }
        translate([-50, 1, -1]) cube([100, 50, 100]);
    }
    p_chest(SEAT_W, lean = SEAT_LEAN);
    p_head(SEAT_NECK, SEAT_HEAD);
}

// Seated body, abstract: merged thighs, merged shins, one torso with the
// arms merged in, and the head.
module seated_body_abstract() {
    hull() for (s = [-1, 1]) {
        translate([s * 3.6, 0, SEAT_HIP_Z]) sphere(r = 3.6);
        translate([s * 3.9, SEAT_KNEE_Y, SEAT_HIP_Z]) sphere(r = 3.0);
    }
    hull() for (s = [-1, 1]) {
        translate([s * 3.9, SEAT_KNEE_Y, SEAT_HIP_Z]) sphere(r = 2.8);
        translate(seat_ankle(s)) sphere(r = 2.3);
    }
    for (s = [-1, 1]) p_foot(seat_ankle(s));
    hull() { seated_pelvis(); seated_chest_spheres(); }
    seg(SEAT_NECK, SEAT_NECK + [0, -0.6, 5], max(2.3, mf(0) / 2), max(2.3, mf(0) / 2));
    translate(SEAT_HEAD) sphere(r = 5);
}

// Clip a seated figure flat at the seat plane (behind the shins) and at the
// soles.
module seated_clip() {
    intersection() {
        children();
        union() {
            translate([-50, -50, 0]) cube([100, 100, 100]);
            translate([-50, -50, SEAT_SOLE]) cube([100, 42, 100]);  // y <= -8
        }
    }
}
