include <../../../lib/figure.scad>
include <../../../lib/people.scad>
include <../../../lib/dog.scad>
// @name: Dog Standing
// @scales: 50 100

// Stylized, faceless medium dog (about 22 in at the shoulder), standing, on a
// thin rounded base slab. Shared design in lib/dog.scad.

module dog_base() {
    hull() for (y = [-8, 8]) translate([0, y, 0]) ccyl(h = BASE_T, d = 13, bottom = false);
}

module model() {
    dog_base();
    dog_clip() translate([0, 0, BASE_T]) dog_standing();
}

figure() model();
