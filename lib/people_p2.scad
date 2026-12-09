// people_p2.scad: posable seated and lying adults (furniture-fit poses).
//
// Include AFTER figure.scad and people.scad:
//
//   include <../../../lib/figure.scad>
//   include <../../../lib/people.scad>
//   include <../../../lib/people_p2.scad>
//
// Real-world inches. Same body parts and proportions as people.scad.

// ---------------------------------------------------------------------------
// Seated, posable. Seated frame as in people.scad: the seat plane is z = 0,
// the figure faces -y and the hip joints are at [±3.6, 0, 3].
//   lean:   chest lean from vertical, deg (+ forward, - reclined).
//   slouch: pelvis rolled back about the hip centre, deg.
//   nod:    extra forward tilt of the head over the chest, deg.

SP_HIP = [0, 0, SEAT_HIP_Z];
function sp_w(slouch = 0) = rot_x(SEAT_W, -slouch, SP_HIP);
// Chest-local point p (waist origin, upright chest) to the seated frame.
function sp_pt(p, lean, slouch = 0) = sp_w(slouch) + rot_x(p, lean);
function sp_shoulder(s, lean, slouch = 0) = sp_pt([s * 8.4, 0, 12.5], lean, slouch);
function sp_neck(lean, slouch = 0) = sp_pt([0, 0, 12.5], lean, slouch);
function sp_head(lean, nod = 4, slouch = 0) =
    sp_neck(lean, slouch) + rot_x([0, 0, 10.4], lean + nod);

module sp_pelvis(slouch = 0) {
    hull() for (s = [-1, 1]) {
        translate(rot_x([s * 4.2, 1.3, 5.5], -slouch, SP_HIP)) sphere(r = 4.0);
        translate(rot_x([s * 4.0, 2.3, 2.8], -slouch, SP_HIP)) sphere(r = 3.4);
    }
}

module sp_chest_spheres(lean, slouch = 0) {
    for (s = [-1, 1]) {
        translate(sp_pt([s * 3.9, 0, 0], lean, slouch)) sphere(r = 3.9);
        translate(sp_pt([s * 6.0, 0, 12.5], lean, slouch)) sphere(r = 3.4);
    }
}

// Torso and head. Detailed: pelvis and chest with the waist crease filled
// at the back. Abstract: one hull.
module sp_torso(lean, nod = 4, slouch = 0, detailed = true) {
    if (detailed) {
        sp_pelvis(slouch);
        hull() sp_chest_spheres(lean, slouch);
        intersection() {
            hull() { sp_pelvis(slouch); sp_chest_spheres(lean, slouch); }
            translate(sp_w(slouch)) rotate([lean, 0, 0])
                translate([-50, 0, -50]) cube([100, 50, 100]);
        }
        p_head(sp_neck(lean, slouch), sp_head(lean, nod, slouch));
    } else {
        hull() { sp_pelvis(slouch); sp_chest_spheres(lean, slouch); }
        n = sp_neck(lean, slouch);
        seg(n, lerp(n, sp_head(lean, nod, slouch), 0.6), max(2.3, mf(0) / 2), max(2.3, mf(0) / 2));
        translate(sp_head(lean, nod, slouch)) sphere(r = 5);
    }
}

// Foot from the ankle, pitched pf degrees toes-down (0 = flat sole).
module p2_foot(ankle, s, pf = 0, k = 1) {
    seg(ankle + rot_x([s * 0.15, -0.9, -1.6] * k, pf),
        ankle + rot_x([s * 0.35, -4.6, -2.1] * k, pf), 1.93 * k, 1.6 * k);
}

// Seated legs. knee and ankle are the RIGHT joints ([+x, y, z]); the left
// side is mirrored. Abstract: both thighs and both shins merged.
// Mirror a right-side point to side s.
function p2m(p, s) = [s * p[0], p[1], p[2]];

module sp_legs(knee, ankle, pf = 0, detailed = true) {
    hip = [3.6, 0, SEAT_HIP_Z];
    if (detailed) for (s = [-1, 1]) {
        seg(p2m(hip, s), p2m(knee, s), 3.4, 2.9);
        seg(p2m(knee, s), p2m(ankle, s), 2.7, 2.2);
        p2_foot(p2m(ankle, s), s, pf);
    } else {
        hull() for (s = [-1, 1]) {
            translate(p2m(hip, s)) sphere(r = 3.6);
            translate(p2m(knee, s)) sphere(r = 3.0);
        }
        hull() for (s = [-1, 1]) {
            translate(p2m(knee, s)) sphere(r = 2.8);
            translate(p2m(ankle, s)) sphere(r = 2.3);
        }
        for (s = [-1, 1]) p2_foot(p2m(ankle, s), s, pf);
    }
}

// Flat seat contact at z = 0 for y >= ye (behind the seat's front edge),
// flat soles at z = sole in front of it. With dep, only the slab from
// -dep to 0 behind ye is removed (a thin seat such as a stool top), so
// legs tucked back under the seat stay.
module sp_clip(sole, ye = -8, dep = undef) {
    intersection() {
        children();
        union() {
            translate([-50, ye, 0]) cube([100, 100, 100]);
            translate([-50, -60, sole]) cube([100, 60 + ye, 100]);
            if (!is_undef(dep)) translate([-50, ye - 0.01, sole]) cube([100, 100, -dep - sole]);
        }
    }
}

// Print a seated figure tilted back T degrees (front rises) and cut flat
// cut inches above its lowest point low (measured from the tilted,
// uncut export). See person_sitting for why this prints support-free:
// the seat plane and every rear-facing surface stay within 45°.
module tilt_print(T, low, cut = 2.0) {
    translate([0, 0, -(low + cut)]) intersection() {
        rotate([-T, 0, 0]) children();
        translate([-100, -100, low + cut]) cube([200, 200, 200]);
    }
}

// ---------------------------------------------------------------------------
// Lying figures print flat. Build them resting on z = 0; lie_flat() cuts
// the underside flat c inches up, which removes every round underside
// steeper than 45° (limb and head radii up to about 4.8 in), and drops the
// result onto z = 0.
module lie_flat(c = 1.4) {
    translate([0, 0, -c]) intersection() {
        children();
        translate([-100, -100, c]) cube([200, 200, 200]);
    }
}

// Lying, posable torso. c is the hip-joint centre; pp, cp and hp pitch the
// pelvis, chest and head about x (rot_x() sense: 0 upright, -90 lying on
// the back with the head toward +y, 90 lying on the front with the head
// toward -y). Points are given in the standing body's local frame (hip
// centre at the origin, waist at z = 7.5, shoulders and neck at z = 20).
function lt_w(c, pp) = c + rot_x([0, 0, 7.5], pp);
function lt_pt(c, pp, cp, p) = lt_w(c, pp) + rot_x(p - [0, 0, 7.5], cp);
function lt_shoulder(s, c, pp, cp) = lt_pt(c, pp, cp, [s * 8.4, 0, 20]);
function lt_neck(c, pp, cp) = lt_pt(c, pp, cp, [0, 0, 20]);
function lt_head(c, pp, cp, hp) = lt_neck(c, pp, cp) + rot_x([0, 0, 10.4], hp);

module lt_pelvis(c, pp) {
    hull() for (s = [-1, 1]) {
        translate(c + rot_x([s * 4.2, 0, 3], pp)) sphere(r = 4.0);
        translate(c + rot_x([s * 3.4, 0, -5], pp)) sphere(r = 3.2);
    }
}
module lt_chest(c, pp, cp) {
    hull() for (s = [-1, 1]) {
        translate(lt_pt(c, pp, cp, [s * 3.9, 0, 7.5])) sphere(r = 3.9);
        translate(lt_pt(c, pp, cp, [s * 6.0, 0, 20])) sphere(r = 3.4);
    }
}
module lt_torso(c, pp, cp, hp, detailed = true) {
    n = lt_neck(c, pp, cp);
    h = lt_head(c, pp, cp, hp);
    if (detailed) {
        lt_pelvis(c, pp);
        lt_chest(c, pp, cp);
        p_head(n, h);
    } else {
        hull() { lt_pelvis(c, pp); lt_chest(c, pp, cp); }
        seg(n, lerp(n, h, 0.6), max(2.3, mf(0) / 2), max(2.3, mf(0) / 2));
        translate(h) sphere(r = 5);
    }
}
