include <../../../lib/figure.scad>
include <../../../lib/people.scad>
// @name: Child
// @scales: 50 100

// Stylized, faceless child, about 4 ft (48 in) tall, facing -y. Same body
// as the adult scaled down, with a bigger head for its size (about 1/6 of
// the height, against 1/7.5 for the adult).

K      = 0.68;        // body scale against the 69 in adult
HEAD   = 4.0;         // head radius, in
H      = head_z(K, HEAD) + HEAD;   // about 48.7 in

module person_abstract() {
    p_capsule([0, 0, 0], [0, 0, 50 * K], 6.5 * K, 8.5 * K);
    translate([0, 0, NECK_Z * K]) cylinder(h = 8 * K, r = max(2.3 * K, mf(0) / 2));
    translate([0, 0, head_z(K, HEAD)]) sphere(r = HEAD);
}

module model() {
    on_base() if (DETAILED) standing_body(K, HEAD); else person_abstract();
}

echo(H = H);
figure() model();
