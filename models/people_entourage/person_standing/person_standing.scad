include <../../../lib/figure.scad>
include <../../../lib/people.scad>
// @name: Standing Person
// @scales: 50 100

// Stylized, faceless standing adult, about 5'9" (69 in) above the base disc.
// The person faces -y. Real-world inches; figure() scales to print size.
// Body parts live in lib/people.scad so every person matches.

module model() {
    on_base() if (DETAILED) adult_standing(); else adult_abstract();
}

figure() model();
