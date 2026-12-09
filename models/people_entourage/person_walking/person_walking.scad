include <../../../lib/figure.scad>
include <../../../lib/people.scad>
// @name: Walking Person
// @scales: 50 100

// Stylized, faceless adult mid-stride (5'9"), facing -y: right leg forward,
// left leg back, arms swinging slightly opposite the legs. The hands stay
// tucked against the hips so they never start as islands in mid-air.

HIP_Z  = 33;          // hips drop a little in a stride
STRIDE = 9;           // ankle offset fore/aft of the hips, in
SWING  = 2.6;         // hand offset fore/aft of the body, in

// Leg s: s = 1 (right) forward, s = -1 (left) back.
function ank(s) = [s * 3.6, -s * STRIDE, 3];

module person_detailed() {
    hc = [0, 0, HIP_Z];
    for (s = [-1, 1]) {
        hip = [s * 3.4, 0, HIP_Z];
        // Front leg nearly straight; back leg's knee bends forward a touch.
        knee = lerp(hip, ank(s), 0.5) + [0, s > 0 ? 0 : -1.0, 0];
        p_leg(hip, knee, ank(s));
    }
    p_pelvis(hc);
    p_chest([0, 0, HIP_Z + 7.5]);
    sz = HIP_Z + 20;                         // shoulder height
    for (s = [-1, 1]) {
        sh = [s * 8.4, 0, sz];
        // Opposite arm to the forward leg swings forward.
        hand = [s * 8.4, s * SWING, sz - 21.6];
        p_arm(sh, lerp(sh, hand, 0.5) + [0, s * 0.3, 0], hand);
        p_tuck(hand, [s * 5.8, s * 1.0, HIP_Z - 6]);
    }
    p_head([0, 0, sz], [0, 0, sz + 10.4]);
}

module person_abstract() {
    // Thick legs mid-stride, merged into a rounded torso with the arms.
    for (s = [-1, 1]) {
        seg([s * 3, 0, HIP_Z], ank(s) + [0, 0, 0.5], 3.4, 2.8);
        seg(ank(s) + [0, 0, -1], ank(s) + [s * 0.3, -3.6, -1.3], 2.4, 2.0);
    }
    hull() {
        translate([0, 0, HIP_Z]) sphere(r = 6);
        translate([0, 0, HIP_Z + 17]) sphere(r = 8.5);
    }
    translate([0, 0, HIP_Z + 20]) cylinder(h = 8, r = max(2.3, mf(0) / 2));
    translate([0, 0, HIP_Z + 31]) sphere(r = 5);
}

WALK_BASE_D = 28;     // wider disc for the stride

module model() {
    // The stride is longer at the front (toes), so shift the figure back a
    // little to centre it on the disc.
    // Turned on the disc so the stride reads in the standard preview view.
    on_base(WALK_BASE_D) rotate(-35) translate([0, 1.5, 0]) if (DETAILED) person_detailed(); else person_abstract();
}

figure() model();
