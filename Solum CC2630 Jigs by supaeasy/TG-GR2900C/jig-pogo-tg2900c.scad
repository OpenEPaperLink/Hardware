// Solum TG-GR2900C (2.9", TI CC2630F128) flashing jig with pogo pins (1 mm barrel).
//
// The window with the 7 pads sits in the battery bay (cover off, CR2450 out).
// There is no room around the window for a plate: the raised part of the
// battery bay starts right at its top edge, the wall is on the right and the
// battery spring below. So the jig is a plug that only goes into the window
// and rests on the PCB.
//
// The pads have no silkscreen; here they are named by position, looking into
// the window from the back with the raised part of the battery bay above it:
//
//      [A1] [A2]      [A4]      <- top row (gap at position 3)
//      [B1] [B2] [B3] [B4]      <- bottom row
//
// Pinout (found by trial, reading and flashing worked):
//   A1 = tag TXD        -> adapter RXD
//   A2 = D/L (DIO11)    -> GND while powering up (ROM bootloader)
//   A4 = VDD            -> adapter 3V3, connect last
//   B2 = tag RXD        -> adapter TXD
//   B4 = GND            -> adapter GND
//   B1, B3 = RST / TEST (not needed; which is which is unknown)
//
// Dimensions taken from a photo, with the window (7.85 x 5.45 mm) as scale:
// 2.0 mm pitch within a row, 3.6 mm between the rows, pads about 1.6 mm.
//
// The pads are so close to the window edge that a hole right above a pad
// would leave only 0.1-0.3 mm of wall. The outer pins are therefore moved by
// `inset` (0.35 mm) towards the centre; the pads are about 1.6 mm wide, so
// the tip still lands on them. Every pin gets a closed hole with at least
// about 0.5 mm of wall.
//
// Because the plug rests on the PCB, the window depth doesn't matter: every
// spring is always pressed in by pin_out (1.3 of 2.5 mm). Hold the plug
// lightly against the spring force; don't press the case.
//
// Setting the pins with the gauge (MODE = "gauge"): put the plug into the
// gauge pocket (both arrows point the same way). Posts reach into the pin
// holes from below. Push each pogo pin in from the top until the spring is
// fully compressed (you feel the stop), fix it with a drop of superglue, let
// it cure, take the plug out. At rest each tip then sits pin_out below the
// plug.
//
// Print: top (with the arrow) on the bed, no supports.
// Orientation: the engraved arrow points to the top row (3 pins, gap on the
// right), i.e. towards the raised part of the battery bay. The plug also
// fits the window the wrong way round, but then the pins miss the pads.

MODE = "jig";        // "jig" or "gauge"

// --- measured / from the photo ------------------------------------------
win_w    = 7.85;    // window width (x, direction of the 4-pad row)
win_h    = 5.45;    // window height (y)
col0_x   = 0.87;    // left window edge -> centre of column 1
pitch_x  = 2.0;
rowA_y   = 1.03;    // top window edge -> centre of the top row
rowB_y   = 4.62;    // top window edge -> centre of the bottom row

// --- pogo pins -----------------------------------------------------------
pin_ch  = 1.10;     // hole for the 1 mm barrel
travel  = 2.5;      // spring travel
pin_out = 1.3;      // tip at rest this far below the plug's underside
inset   = 0.35;     // outer pins moved this far from the pad centre towards the middle

// --- plug ------------------------------------------------------------------
fit     = 0.30;     // total play in the window
plug_h  = 6.0;      // sticks out about 2 mm at ~3.7 mm window depth
arrow   = 1.4;      // arrow between the rows, points to the top row
mark_d  = 0.4;      // engraving depth

// --- gauge ------------------------------------------------------------------
gauge_clear = 0.15; // play around the plug in the pocket
gauge_wall  = 2.0;
gauge_depth = 4.0;  // pocket depth
gauge_base  = 1.5;
post_d      = 0.85; // posts reaching into the pin holes from below

names = ["A1", "A2", "A4", "B1", "B2", "B3", "B4"];
cols  = [0, 1, 3, 0, 1, 2, 3];
rows  = [0, 0, 0, 1, 1, 1, 1];

$fn = 24;
pw = win_w - fit;
ph = win_h - fit;
// model: x to the right, y up, z=0 = underside of the plug (on the PCB)
function pad(i) = [col0_x + cols[i] * pitch_x - fit / 2,
                   win_h - (rows[i] == 0 ? rowA_y : rowB_y) - fit / 2];
// pin position: outer pins moved inwards by inset (the pad is ~1.6 mm, the
// tip still hits it) so every hole keeps a wall
function pin(i) = pad(i) + [cols[i] == 0 ? inset : (cols[i] == 3 ? -inset : 0),
                            rows[i] == 0 ? -inset : inset];

module channels(h) {
    for (i = [0 : 6]) {
        p = pin(i);
        translate([p[0], p[1], -1]) cylinder(d = pin_ch, h = h + 2);
    }
}

module jig() {
    difference() {
        cube([pw, ph, plug_h]);
        channels(plug_h);
        // arrow between the rows, pointing to the top row
        translate([pw / 2, ph / 2, plug_h - mark_d])
            linear_extrude(1) polygon([[-arrow / 2, -arrow / 2], [arrow / 2, -arrow / 2], [0, arrow / 2]]);
    }
}

// Gauge: pocket the size of the window, with posts of height travel - pin_out
// at the bottom. Pin pushed in to the stop -> its tip then sits pin_out
// below the plug at rest.
module gauge() {
    post_h = travel - pin_out;                 // 1.2 mm
    difference() {
        translate([-gauge_clear - gauge_wall, -gauge_clear - gauge_wall, -gauge_base])
            cube([pw + 2 * (gauge_clear + gauge_wall), ph + 2 * (gauge_clear + gauge_wall),
                  gauge_base + gauge_depth]);
        translate([-gauge_clear, -gauge_clear, 0])
            cube([pw + 2 * gauge_clear, ph + 2 * gauge_clear, gauge_depth + 1]);
        // same arrow on the gauge rim, top side
        translate([pw / 2, ph + gauge_clear + gauge_wall / 2, gauge_depth - mark_d])
            linear_extrude(1) polygon([[-arrow / 2, -arrow / 2], [arrow / 2, -arrow / 2], [0, arrow / 2]]);
    }
    for (i = [0 : 6]) {
        p = pin(i);
        translate([p[0], p[1], 0]) cylinder(d = post_d, h = post_h);
    }
}

if (MODE == "gauge") gauge(); else jig();
