// dog.scad: a shared stylized, faceless medium dog (about 22 in at the
// shoulder, 38 in nose to tail), in standing and sitting poses.
//
// Include AFTER figure.scad and people.scad (it uses seg(), mf(), ccyl()):
//
//   include <../../../lib/figure.scad>
//   include <../../../lib/people.scad>
//   include <../../../lib/dog.scad>
//
// Real-world inches. The dog faces -y, centred on x = 0, paws on z = 0.
// Parts that dip below z = 0 are meant to be clipped by the caller (see
// dog_clip()). Legs are at least 0.8 mm printed at 1:50 (2.6 in thick).
//
// Printability: the belly is a narrow flat keel with 45° sides between the
// front and back legs (a short bridge, about 8 mm at 1:50); the muzzle,
// ears and tail all rise at 45° or more.

DOG_LEG_R = max(1.3, mf(0) / 2);          // leg radius, in

// Key points (standing).
DOG_CHEST = [0, -8, 15.5];   DOG_CHEST_R = 5.4;
DOG_RUMP  = [0, 8.5, 15.2];  DOG_RUMP_R  = 4.8;
DOG_HEAD  = [0, -15.5, 25];  DOG_HEAD_R  = 3.7;
// Collar point (front of the neck), where a leash clips on.
DOG_COLLAR = [0, -14.2, 20.5];

// Flat keel under the body: z = DOG_BELLY_Z, half-width 1.6.
DOG_BELLY_Z = 10.2;

// Head: skull, muzzle angled slightly down, ear nubs. h = skull centre,
// tilt = extra nose-down tilt in degrees.
module dog_head(h = DOG_HEAD, tilt = 0) {
    translate(h) rotate([-tilt, 0, 0]) {
        sphere(r = DOG_HEAD_R);
        // Muzzle: tapers forward; its underside is filled back to the
        // throat so the chin does not overhang.
        hull() {
            sphere(r = 2.4);
            translate([0, -6.2, -1.2]) sphere(r = 1.7);
            translate([0, -1.0, -3.4]) sphere(r = 1.5);
        }
        // Ear nubs, folded up and back.
        for (s = [-1, 1])
            seg([s * 2.0, 0.8, 2.2], [s * 2.8, 1.6, 3.9], 1.4, 1.1);
    }
}

// Standing dog, detailed (1:50).
module dog_standing_detailed() {
    // Body: chest and rump, with a 45° keel down to a flat belly strip.
    hull() {
        translate(DOG_CHEST) sphere(r = DOG_CHEST_R);
        translate(DOG_RUMP) sphere(r = DOG_RUMP_R);
        translate([-1.6, -8, DOG_BELLY_Z]) cube([3.2, 15, 0.1]);
    }
    // Neck up to the head (thick, so the throat stays under 45°).
    hull() {
        translate(DOG_CHEST + [0, -2.5, 2.5]) sphere(r = 3.8);
        translate(DOG_HEAD + [0, 1.0, -0.5]) sphere(r = 2.8);
    }
    dog_head();
    // Front legs: straight posts.
    for (s = [-1, 1]) {
        seg([s * 2.6, -8.3, 12], [s * 2.6, -8.8, 1.2], DOG_LEG_R, DOG_LEG_R);
        seg([s * 2.6, -8.8, 1.0], [s * 2.6, -10.4, 1.0], 1.3, 1.2);   // paw
    }
    // Back legs: thigh, then the hock angled back, then the paw.
    for (s = [-1, 1]) {
        hull() {
            translate([s * 2.4, 8.5, 14]) sphere(r = 3.4);
            translate([s * 2.8, 7.2, 8]) sphere(r = 2.0);
        }
        seg([s * 2.8, 7.2, 8], [s * 2.8, 9.6, 3.5], DOG_LEG_R, DOG_LEG_R);
        seg([s * 2.8, 9.6, 3.5], [s * 2.8, 9.2, 1.2], DOG_LEG_R, DOG_LEG_R);
        seg([s * 2.8, 9.2, 1.0], [s * 2.8, 7.8, 1.0], 1.3, 1.2);      // paw
    }
    // Tail nub, up and back at about 50°.
    seg(DOG_RUMP + [0, 3.6, 1.8], DOG_RUMP + [0, 6.8, 5.6], 1.4, 1.1);
}

// Standing dog, abstract (1:100 / 1:200): body, head and leg panels.
module dog_standing_abstract() {
    hull() {
        translate(DOG_CHEST) sphere(r = DOG_CHEST_R);
        translate(DOG_RUMP) sphere(r = DOG_RUMP_R);
        translate([-1.6, -8, DOG_BELLY_Z]) cube([3.2, 15, 0.1]);
    }
    hull() {
        translate(DOG_CHEST + [0, -2.5, 2.5]) sphere(r = 3.8);
        translate(DOG_HEAD) sphere(r = DOG_HEAD_R);
    }
    hull() {
        translate(DOG_HEAD) sphere(r = DOG_HEAD_R);
        translate(DOG_HEAD + [0, -5.5, -1.5]) sphere(r = 2.2);
        translate(DOG_HEAD + [0, -1, -3.5]) sphere(r = 1.8);
    }
    // Each leg pair is one solid panel (reads as legs from the side).
    for (y = [-8.8, 8.6]) hull() for (s = [-1, 1]) {
        translate([s * 2.4, y, 12]) sphere(r = 2.0);
        translate([s * 2.4, y - 0.8, 0]) translate([0, 0, -1]) cylinder(r = 2.0, h = 2.5);
    }
    seg(DOG_RUMP + [0, 3.6, 1.8], DOG_RUMP + [0, 6.8, 5.6], 1.6, 1.6);
}

module dog_standing(detailed = DETAILED) {
    if (detailed) dog_standing_detailed(); else dog_standing_abstract();
}

// Sitting dog: haunches on the ground, front legs straight, head up.
SIT_CHEST = [0, -3.5, 16.5];
SIT_HEAD  = [0, -6.5, 28.5];
module dog_sitting(detailed = DETAILED) {
    // Body from the haunches up to the chest; filled down to the ground
    // behind the front legs (the folded hind legs), so nothing overhangs.
    hull() {
        translate([0, 6.5, 5.5]) sphere(r = 5.2);                 // rump
        translate(SIT_CHEST) sphere(r = 4.8);
        translate([-2, -3.0, 6]) cube([4, 6, 0.1]);               // belly keel
    }
    // Hind thighs folded on each side, with the hind paws forward.
    for (s = [-1, 1]) {
        hull() {
            translate([s * 3.2, 4.0, 4.4]) sphere(r = 4.2);
            translate([s * 3.4, -2.2, 1.2]) sphere(r = 1.6);
        }
        seg([s * 3.4, -2.2, 1.0], [s * 3.4, -4.2, 1.0], 1.4, 1.2);
    }
    // Front legs, straight down from the chest.
    for (s = [-1, 1]) {
        if (detailed) {
            seg([s * 2.4, -4.6, 14], [s * 2.4, -5.6, 1.2], DOG_LEG_R, DOG_LEG_R);
            seg([s * 2.4, -5.6, 1.0], [s * 2.4, -7.4, 1.0], 1.3, 1.2);
        }
    }
    if (!detailed) hull() for (s = [-1, 1]) {
        translate([s * 2.3, -4.6, 13]) sphere(r = 2.0);
        translate([s * 2.3, -6.0, 0]) translate([0, 0, -1]) cylinder(r = 2.0, h = 2.5);
    }
    // Neck and head.
    hull() {
        translate(SIT_CHEST + [0, -1.2, 2.5]) sphere(r = 3.8);
        translate(SIT_HEAD + [0, 1.0, -1]) sphere(r = 2.8);
    }
    if (detailed) dog_head(SIT_HEAD, tilt = 8);
    else hull() {
        translate(SIT_HEAD) sphere(r = DOG_HEAD_R);
        translate(SIT_HEAD + [0, -5.5, -2]) sphere(r = 2.2);
        translate(SIT_HEAD + [0, -1, -3.5]) sphere(r = 1.8);
    }
    // Tail curled on the ground beside the haunches.
    seg([1.5, 11, 1.4], [5.5, 8.5, 1.4], 1.4, 1.2);
}

// Clip anything below z = 0 (paws, tail) flat.
module dog_clip() {
    intersection() {
        children();
        translate([-100, -100, 0]) cube([200, 200, 200]);
    }
}
