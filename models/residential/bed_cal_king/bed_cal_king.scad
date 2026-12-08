include <../../../lib/figure.scad>
// @name: California King Bed

// CAL KING mattress 72 x 84 in on a low platform with a headboard
// (same construction as bed_queen).
MAT_W = 72;  MAT_L = 84;  MAT_H = 10;
RIM   = 1;                    // platform lip around the mattress
HB_T  = 3;                    // headboard thickness
FOOT_W = MAT_W + 2 * RIM;
FOOT_L = MAT_L + 2 * RIM + HB_T;
PLAT_H = 12;                  // platform top (mattress sits here)
HB_H   = 46;                  // headboard height above floor
TOP    = PLAT_H + MAT_H;      // mattress top, 22 in

// Pillows: one on a twin-width mattress, two otherwise, max 36 wide.
N_PIL  = MAT_W < 45 ? 1 : 2;
PIL_G  = 2;
PIL_W  = min(36, (MAT_W - 6 - (N_PIL - 1) * PIL_G) / N_PIL);
PIL_X0 = RIM + (MAT_W - N_PIL * PIL_W - (N_PIL - 1) * PIL_G) / 2;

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
                // Pillows against the headboard.
                for (i = [0 : N_PIL - 1])
                    translate([PIL_X0 + i * (PIL_W + PIL_G), FOOT_L - HB_T - 20, TOP - 0.5])
                        cbox([PIL_W, 18, 5.5], c = 2);
                // Duvet over the lower part of the mattress, a touch wider.
                duvet_l = MAT_L - 24;
                translate([RIM - 0.5, RIM - 0.5, PLAT_H])
                    cbox([MAT_W + 1, duvet_l, MAT_H + 1.5], c = 1.5, bottom = false);
                // Folded-back band at the top edge of the duvet.
                translate([RIM - 0.5, RIM - 0.5 + duvet_l - 12, TOP + 1])
                    cbox([MAT_W + 1, 12, 1.8], c = 0.8);
            }
        }
        bed_label("CAL KING", "CK", FOOT_W, FOOT_L);
    }
}

figure() model();
