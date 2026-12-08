include <../../../lib/figure.scad>
// @name: Pallet
// @scales: 50 100

// Empty GMA pallet (40 x 48 in), fork pockets on the 40 in faces. Prints
// right side up on its solid bottom deck. Slides into any pallet rack level.
include <pallet.scad>

module model() pallet();

figure() model();
