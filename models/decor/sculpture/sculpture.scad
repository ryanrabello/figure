include <../../../lib/figure.scad>
// @name: Sculpture (Cairn)
// @scales: 50

// Decorative stacked-stone cairn, about 8 tall and 8 wide. Each stone is a
// revolved profile (flat bottom, flaring out at 35°, then a rounded dome),
// stretched 1.25x in x so it looks like a pebble; the stretch turns the 35°
// flare into at most 41°, still under 45°. Each stone sinks into the dome
// below until its flat bottom is fully buried, so nothing bridges.
// Real-world inches.

SX    = 1.25;                         // pebble stretch (x)
FLARE = 0.7;                          // dr/dz of the underside: tan(35°)
LIP   = 0.8;                          // R - bottom radius

// Stones bottom up: [R (before stretch), height, twist°, x shift, y shift].
STONES = [
    [3.2, 2.5,   0,  0.0,  0.0],
    [2.6, 2.3,  25,  0.2,  0.1],
    [2.0, 2.1, -20, -0.1,  0.0],
    [1.4, 1.9,  40,  0.1, -0.1],
];

function flare_h(s) = LIP / FLARE;
function dome_h(s) = s[1] - flare_h(s);
// Depth a stone must sink into the dome below so its stretched flat bottom
// (radius (R - LIP) * SX) lies inside the dome's narrow (unstretched) width.
function sink(lo, up) = let(need = (up[0] - LIP) * SX + 0.3,
                            f = min(need / lo[0], 0.99))
    dome_h(lo) * (1 - sqrt(1 - f * f));
function zat(i) = i == 0 ? 0
    : zat(i - 1) + STONES[i - 1][1] - sink(STONES[i - 1], STONES[i]);

module stone(s) {
    R = s[0];  rb = R - LIP;  fh = flare_h(s);  dh = dome_h(s);
    scale([SX, 1, 1]) rotate_extrude($fn = 64) union() {
        polygon([[0, 0], [rb, 0], [R, fh], [0, fh]]);
        translate([0, fh]) intersection() {
            scale([R, dh]) circle(r = 1, $fn = 64);
            square([R, dh]);
        }
    }
}

module model() {
    translate([STONES[0][0] * SX, STONES[0][0], 0])
        for (i = [0 : len(STONES) - 1]) let(s = STONES[i])
            translate([s[3], s[4], zat(i)]) rotate(s[2]) stone(s);
}

N = len(STONES);
echo(str("sculpture: H = ", zat(N - 1) + STONES[N - 1][1], " in"));
figure() model();
