include <../../../lib/figure.scad>
// @name: Pool Floats
// @scales: 50

// Two pool floats as one piece: a 72 x 30 in lounger raft (tube ribs and a
// pillow) with a 42 in donut ring float leaning against its corner. Both
// are cut flat at the waterline, so they sit on a pool's water surface.
RAFT = [72, 30, 4];
RING_R = 16;  TUBE = 5;          // ring: centre radius, tube radius

module model() {
    // raft with rounded (big-chamfer) edges and lengthwise tube grooves
    difference() {
        cbox(RAFT, c = 1.5, bottom = false);
        g = mg(1);  d = mm2in(0.4);
        if (DETAILED) for (y = [RAFT[1] / 5 : RAFT[1] / 5 : RAFT[1] - 1])
            translate([10, y - g / 2, RAFT[2] - d]) cube([RAFT[0] - 12, g, 1]);
    }
    // pillow at the head end
    translate([1.5, 2, RAFT[2] - 0.3]) cbox([8, RAFT[1] - 4, 2.3], c = 1.2, bottom = false);
    // donut ring float, top half of a torus, touching the raft's corner
    translate([RAFT[0] + 12, RAFT[1] + 11, 0])
        rotate_extrude($fn = 64) translate([RING_R, 0]) intersection() {
            circle(r = TUBE, $fn = 32);
            translate([-TUBE, 0]) square(2 * TUBE);
        }
}

figure() model();
