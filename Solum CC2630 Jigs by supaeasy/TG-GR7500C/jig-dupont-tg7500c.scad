// Solum TG-GR7500C (CC2630) flashing block for Dupont jumper wires (male ends).
// Push it into the window on the back of the tag by hand.
//
// All positions are as seen looking at the back of the tag with the window
// oriented like this (QR sticker at the top edge of the window):
//
//            [TXD] [RXD] [BAT]      <- row A
//   [TI_DN]  [GND] [T/M] [RST]      <- row B
//
// Pockets exist for BAT, RXD, TXD, GND and TI_DN only.
// The plug housings slide: push each wire down until its pin sits on the pad.
// Print with the narrow end on the bed, no supports needed.
//
// THE DIMENSIONS BELOW ARE ESTIMATED FROM PHOTOS. Measure and correct them
// before printing.

// --- measure these on the tag -------------------------------------------
win_w   = 17.0;  // window width  (direction of the 4-pad row)
win_h   = 15.0;  // window height
pitch_x = 3.6;   // pad pitch along the 4-pad row
pitch_y = 2.5;   // distance between row A and row B
tidn_x  = 3.6;   // window left edge -> centre of TI_DN pad
rowA_y  = 7.0;   // window top edge  -> centre of row A
depth   = 4.6;   // case surface -> PCB (plug stays 0.5 short of it)

// --- print / fit ----------------------------------------------------------
fit     = 0.3;   // total play of the plug in the window
housing = 2.54;  // Dupont housing edge length
tol     = 0.20;  // clearance per pocket; lower = tighter fit
rim     = 3.0;   // how far the upper part overhangs the window
top     = 13.0;  // total height

// ---------------------------------------------------------------------------
pw = win_w - fit;
ph = win_h - fit;
pd = depth - 0.5;
p  = housing + tol;

// pad centre in block coordinates (origin = lower left corner seen from above)
function px(col) = tidn_x + col * pitch_x - fit / 2;           // col 0 = TI_DN column
function py(rowB) = ph - (rowA_y + (rowB ? pitch_y : 0) - fit / 2);

module pocket(col, rowB) {
    translate([px(col) - p / 2, py(rowB) - p / 2, -1]) cube([p, p, top + 2]);
}
module pocket_pair(col) {
    w = 2 * housing + tol;
    translate([px(col) - p / 2, (py(false) + py(true)) / 2 - w / 2, -1]) cube([p, w, top + 2]);
}

difference() {
    union() {
        cube([pw, ph, pd]);
        // 45 degree flare, so it prints without supports
        hull() {
            translate([0, 0, pd - 0.01]) cube([pw, ph, 0.01]);
            translate([-rim, -rim, pd + rim]) cube([pw + 2 * rim, ph + 2 * rim, 0.01]);
        }
        translate([-rim, -rim, pd + rim]) cube([pw + 2 * rim, ph + 2 * rim, top - pd - rim]);
    }
    pocket(3, false);   // BAT
    pocket(2, false);   // RXD
    pocket_pair(1);     // TXD (row A) + GND (row B)
    pocket(0, true);    // TI_DN
    // orientation mark: cut corner next to TI_DN
    translate([-rim, -rim, pd + rim + 0.5]) rotate([0, 0, 45]) cube([4, 4, top], center = true);
}
