// figure.scad: shared helpers for every model.
//
// Models are written at REAL-WORLD SIZE IN INCHES. Wrap the model in
// figure() and it is scaled to printed millimetres for 1:SCALE.
//
//   include <../../../lib/figure.scad>
//   module model() { cbox([60, 80, 18]); }
//   figure() model();
//
// Override the scale from the CLI: openscad -D SCALE=100 ...

SCALE       = 50;    // 1:SCALE
NOZZLE      = 0.4;   // mm
MIN_FEATURE = 0.8;   // mm printed: thinnest wall/post
MIN_GAP     = 0.4;   // mm printed: narrowest slot/gap
CHAMFER_MM  = 0.4;   // mm printed: edge chamfer (softens pointy corners)
LABEL_DEPTH = 0.3;   // mm printed: debossed bed label depth

// Printed mm per real-world inch.
IN = 25.4 / SCALE;

// true at 1:50 (detailed), false at 1:100 / 1:200 (abstract).
DETAILED = SCALE <= 60;

$fn = DETAILED ? 32 : 20;

// Inch helpers: clamp a real-world dimension so it prints.
function mf(x) = max(x, MIN_FEATURE / IN);   // min feature, inches
function mg(x) = max(x, MIN_GAP / IN);       // min gap, inches
function mm2in(x) = x / IN;                  // printed mm -> inches

// Chamfer size in inches, limited to a third of the smallest side so thin
// parts keep their thickness.
function ch(size, c = undef) =
    min(is_undef(c) ? CHAMFER_MM / IN : c,
        min(size[0], size[1], size[2]) / 3);

// Scale real-world inches to printed mm.
module figure() { scale(IN) children(); }

// Box with every edge chamfered at 45°. A bottom chamfer leans inward at
// 45°, which prints without supports. bottom=false keeps a sharp bottom
// edge for full bed contact, or when stacking flush on another part.
module cbox(size, c = undef, center = false, bottom = true) {
    k = ch(size, c);
    translate(center ? -size / 2 : [0, 0, 0])
    if (k <= 0) cube(size);
    else hull() {
        zb = bottom ? k : 0;
        translate([0, k, zb]) cube([size[0], size[1] - 2*k, size[2] - k - zb]);
        translate([k, 0, zb]) cube([size[0] - 2*k, size[1], size[2] - k - zb]);
        translate([k, k, 0])  cube([size[0] - 2*k, size[1] - 2*k, size[2]]);
    }
}

// Vertical cylinder with chamfered top (and optionally bottom) rim.
module ccyl(h, d = undef, r = undef, c = undef, bottom = true) {
    rr = is_undef(r) ? d / 2 : r;
    k = ch([2*rr, 2*rr, h], c);
    zb = bottom ? k : 0;
    hull() {
        translate([0, 0, zb]) cylinder(h = h - k - zb, r = rr);
        cylinder(h = h, r = rr - k);
    }
}

// Debossed size label on the UNDERSIDE of a bed (z = 0 plane), mirrored so it
// reads correctly when the bed is flipped over. Call it inside difference().
// w, l: bed footprint in inches (x, y). The full name is used when it fits,
// the short code otherwise. If neither fits with a 0.4 mm stroke, nothing is
// cut.
module bed_label(name, short, w, l) {
    pw = w * IN; pl = l * IN;            // footprint, printed mm
    // Text runs along the bed's length (y). Liberation Sans Bold: stroke is
    // about 0.16 * size, so size >= 2.6 mm gives a 0.4 mm stroke. Caps advance
    // up to about 0.8 * size per glyph.
    min_size = 2.6;
    function fit(t) = min(pw * 0.45, (pl * 0.75) / (0.8 * len(t)));
    s_full = fit(name);
    s_short = fit(short);
    txt  = s_full >= min_size ? name : short;
    size = min(s_full >= min_size ? s_full : s_short, 8);
    if (size >= min_size)
        translate([w / 2, l / 2, -0.01])
        scale(1 / IN)
        linear_extrude(LABEL_DEPTH + 0.01)
        mirror([1, 0, 0])
        rotate(90)
        text(txt, size = size, font = "Liberation Sans:style=Bold",
             halign = "center", valign = "center");
}

// ---------------------------------------------------------------------------
// Print orientation. build.sh renders preview PNGs with -D PREVIEW=true, so
// previews show the model upright while the STL is exported print-ready.
PREVIEW = false;

// Lay a model on its back for printing: the back face (plane y = d) goes to
// the bed and the front (y = 0) faces up. Upright in previews.
module lay_on_back(d) {
    if (PREVIEW) children();
    else translate([0, 0, d]) rotate([-90, 0, 0]) children();
}

// ---------------------------------------------------------------------------
// Fit system (real inches, fixed at every scale). Shelving keeps these clear
// openings whatever its panel thickness, and accessories are sized to fit
// them, so any piece drops into any slot.

// Bookcase: each opening is 33 wide, 12.5 tall and 11 deep.
SHELF_OPEN_W = 33;
SHELF_OPEN_H = 12.5;
SHELF_OPEN_D = 11;
// Shelf accessories (books, vases, decor): at most 11 tall and 10 deep.
// Width is free (a whole row may be up to SHELF_OPEN_W).
SHELF_ITEM_MAX_H = 11;
SHELF_ITEM_MAX_D = 10;

// Pallet rack bay: 92 clear between uprights, 44 clear per level, 42 deep.
RACK_OPEN_W = 92;
RACK_OPEN_H = 44;
RACK_OPEN_D = 42;
// Pallet loads: GMA pallet 40 wide x 48 deep (overhangs the 42-deep deck
// front and back like a real rack), total height at most 40. Two fit side by
// side per level.
PALLET_W = 40;
PALLET_D = 48;
PALLET_H = 5.5;
RACK_LOAD_MAX_H = 40;

// ---------------------------------------------------------------------------
// Multi-part kits (a "// @parts: a b c" line in the model). build.sh exports
// each part with -D PART="a"; PART = "all" shows the assembly (previews).
PART = "all";
// Printed clearance per side for parts that slide together (peg in hole),
// in mm, NOT scaled.
FIT_CLEARANCE = 0.2;
