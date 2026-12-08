include <../../../lib/figure.scad>
// @name: Office Chair
// @scales: 50 100

// Stylized swivel task chair, front at -y, centred on the column.
// Solid five-star base (no casters), gas column, a seat shell whose
// underside tapers at 45° to the column, a slightly reclined back and
// T-arms with 45° pads.
BR  = 13;           // star base radius
SZ  = 18;           // seat shell top
SW  = 20;  SD = 19; // seat size
CT  = 2.5;          // cushion thickness
COL = mf(2.8);      // column diameter

module star() {
    ccyl(h = 3, r = 3.5);                              // hub
    for (a = [0 : 72 : 359]) hull() {
        ccyl(h = 2.5, r = 1.5);
        rotate(a + 90) translate([BR - 1.5, 0, 0]) ccyl(h = 2.2, r = 1.5);
    }
}

module seat() {
    // shell: 45° taper from a column-sized block up to the seat outline
    hull() {
        translate([-0.95, -0.95, SZ - 9.6]) cube([1.9, 1.9, 0.1]);
        translate([-SW/2, -SD/2, SZ - 0.5]) cube([SW, SD, 0.5]);
    }
    translate([-SW/2, -SD/2, SZ - 0.5]) cbox([SW, SD, CT + 0.5], c = DETAILED ? 1 : undef);
}

module back() {
    bt = mf(2.5);
    translate([0, SD/2 - bt, SZ + CT - 1]) rotate([-10, 0, 0])
        translate([-9, 0, 0]) cbox([18, bt, 21], c = DETAILED ? 1 : undef);
}

module arm(s) {
    pw = mf(1.8);
    x0 = s > 0 ? SW/2 - pw : -SW/2;
    translate([x0, -2, SZ + CT - 0.5]) cbox([pw, 3.5, 7.5]);
    hull() {
        translate([x0, -2, SZ + CT + 2]) cube([pw, 3.5, 0.1]);
        translate([x0 - (s > 0 ? 0.6 : 0), -6.5, SZ + CT + 6.5]) cbox([pw + 0.6, 12, 1.5]);
    }
}

module model() translate([BR, BR, 0]) {
    if (DETAILED) {
        star();
        ccyl(h = SZ - 7, d = COL);
        translate([0, 0, 2]) ccyl(h = 5, d = COL + 1.2);  // column shroud
        seat();
        back();
        arm(1); arm(-1);
    } else {
        ccyl(h = 2, r = BR - 2);
        ccyl(h = SZ - 7, d = COL);
        seat();
        back();
    }
}

figure() model();
