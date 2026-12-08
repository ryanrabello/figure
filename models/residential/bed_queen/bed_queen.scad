include <../../../lib/figure.scad>
// @name: Queen Bed

// Queen mattress 60 x 80 in on a low platform with a headboard.
MAT_W = 60;  MAT_L = 80;  MAT_H = 10;
RIM   = 1;                    // platform lip around the mattress
HB_T  = 3;                    // headboard thickness
FOOT_W = MAT_W + 2 * RIM;                 // 62
FOOT_L = MAT_L + 2 * RIM + HB_T;          // 85
PLAT_H = 12;                  // platform top (mattress sits here)
HB_H   = 46;                  // headboard height above floor
TOP    = PLAT_H + MAT_H;      // mattress top, 22 in

module model() {
    difference() {
        union() {
            // Platform base: solid, flat bottom.
            cbox([FOOT_W, FOOT_L - HB_T, PLAT_H]);
            // Headboard at the head end (high y).
            translate([0, FOOT_L - HB_T, 0])
                cbox([FOOT_W, HB_T, HB_H]);
            // Mattress.
            translate([RIM, RIM, PLAT_H - 0.5])
                cbox([MAT_W, MAT_L, MAT_H + 0.5], c = DETAILED ? 1.5 : undef);

            if (DETAILED) {
                // Two pillows against the headboard.
                for (i = [0, 1])
                    translate([RIM + 3 + i * 28, FOOT_L - HB_T - 20, TOP - 0.5])
                        cbox([26, 18, 5.5], c = 2);
                // Duvet over the lower part of the mattress, a touch wider.
                duvet_l = 56;
                translate([RIM - 0.5, RIM - 0.5, PLAT_H])
                    cbox([MAT_W + 1, duvet_l, MAT_H + 1.5], c = 1.5, bottom = false);
                // Folded-back band at the top edge of the duvet.
                translate([RIM - 0.5, RIM - 0.5 + duvet_l - 12, TOP + 1])
                    cbox([MAT_W + 1, 12, 1.8], c = 0.8);
            }
        }
        bed_label("QUEEN", "Q", FOOT_W, FOOT_L);
    }
}

figure() model();
