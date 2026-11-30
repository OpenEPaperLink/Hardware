// Solum TG-GR4200C (4.2", TI CC2630F128) flashing jig for Dupont jumper wires
// (male plugs).
//
// The block goes into the window on the back of the tag (18.06 x 13.96 mm).
// The 7 pads are on a ~1.92 mm pitch, but Dupont housings are 2.54 mm wide.
// So the channels fan out: at the bottom a narrow channel guides the pin onto
// the pad, further up the housing sits in a pocket far enough from its
// neighbours.
//
// Coordinates as seen from the back, QR sticker at the bottom of the window:
//
//            [RST] [TXD] [VDD]      <- row A (top)
//     [D/L]  [RXD] [TEST][GND]      <- row B
//      ......QR sticker......
//
// Wiring: adapter TXD -> RXD, adapter RXD -> TXD, GND -> GND,
// 3V3 -> VDD (connect last), D/L (DIO11) on GND while powering up.
//
// The chamfered corner on top points to the QR side on the left (D/L).
// Print: labelled top on the bed, plug pointing up, no supports.
//
// Known issue: `depth` was only roughly measured. On the tag this was built
// for the pins only touched the pads when the jig was pressed hard, and a
// display broke doing that. Measure your tag and, if in doubt, increase
// `depth` (or `pin_len`) a little so the plugs can slide further down;
// push the individual plugs, never the case.

// --- measured ---------------------------------------------------------------
win_w   = 13.96;  // window width (x, direction of the 4-pad row)
win_h   = 18.06;  // window height (y)
col0_x  = 6.68;   // left window edge -> centre of column 0 (D/L)  (from photo)
rowA_y  = 6.37;   // top window edge -> centre of row A           (from photo)
pitch_x = 1.92;
pitch_y = 1.96;
depth   = 3.7;    // case surface -> PCB (approx., measured)

// --- Dupont / print -----------------------------------------------------------
pin_len  = 6.0;   // pin length below the housing
pin_hole = 1.4;   // channel for the 0.64 mm pin (1.0 was too tight)
housing  = 2.54;  // housing edge
tol      = 0.45;  // play per pocket (0.20 was too tight)
wall     = 0.45;  // minimum wall between two pockets
fit      = 0.30;  // total play of the plug in the window
gap      = 0.5;   // plug ends this far above the PCB
rim      = 4.0;   // collar beyond the window
rim_l    = 8.5;   // wider on the left, where the steepest pockets go
top      = 15.0;  // top surface above the PCB
fan_cx   = 11.5;  // fan centre in x (right, little room there)
label_h  = 1.6;   // engraved label height
label_d  = 0.4;   // engraving depth

names = ["RST", "TXD", "VDD", "D/L", "RXD", "TEST", "GND"];
cols  = [1, 2, 3, 0, 1, 2, 3];
rows  = [0, 0, 0, 1, 1, 1, 1];

// ---------------------------------------------------------------------------
$fn = 32;
pocket = housing + tol;
fan_cy = win_h - (rowA_y + pitch_y / 2);
function pad(i) = [col0_x + cols[i] * pitch_x, win_h - (rowA_y + rows[i] * pitch_y)];
function axis(p, k) = let(dx = (p[0] - fan_cx) * k, dy = (p[1] - fan_cy) * k,
                          n = sqrt(dx * dx + dy * dy + 1)) [dx / n, dy / n, 1 / n];
function at(p, u, z) = [p[0] + u[0] / u[2] * z, p[1] + u[1] / u[2] * z];
function gap2(i, j, k) = let(a = pad(i), b = pad(j), ua = axis(a, k), ub = axis(b, k),
                             z = (pin_len - 0.5) * max(ua[2], ub[2]),
                             pa = at(a, ua, z), pb = at(b, ub, z))
    max(abs(pa[0] - pb[0]), abs(pa[1] - pb[1]));
function min_gap(k) = min([for (i = [0 : 5]) for (j = [i + 1 : 6]) gap2(i, j, k)]);
function find_k(k = 0) = min_gap(k) >= pocket + wall ? k : find_k(k + 0.002);
k = find_k();
echo(str("fan k=", k, ", smallest pocket spacing ", min_gap(k), " mm, pocket ", pocket, " mm"));

// box along axis u through pad p, from t0 to t1, cross-section w x w
module tilted(p, u, t0, t1, w) {
    wx = let(v = [1 - u[0] * u[0], -u[0] * u[1], -u[0] * u[2]]) v / norm(v);
    wy = cross(u, wx);
    multmatrix([[wx[0], wy[0], u[0], p[0]],
                [wx[1], wy[1], u[1], p[1]],
                [wx[2], wy[2], u[2], 0],
                [0, 0, 0, 1]])
        translate([-w / 2, -w / 2, t0]) cube([w, w, t1 - t0]);
}

difference() {
    union() {
        translate([fit / 2, fit / 2, gap]) cube([win_w - fit, win_h - fit, depth - gap]);
        translate([-rim_l, -rim, depth]) cube([win_w + rim + rim_l, win_h + 2 * rim, top - depth]);
    }
    for (i = [0 : 6]) {
        p = pad(i);
        u = axis(p, k);
        tilted(p, u, -1, pin_len, pin_hole);
        tilted(p, u, pin_len - 0.5, top / u[2] + 5, pocket);
        // pad name next to the pocket: row A above, row B below
        q = at(p, u, top);
        ly = q[1] + (pocket / 2 + label_h / 2 + 0.8) * (rows[i] == 0 ? 1 : -1);
        translate([q[0], ly, top - label_d])
            linear_extrude(label_d + 1)
                text(names[i], size = label_h, font = "Liberation Sans:style=Bold",
                     halign = "center", valign = "center");
    }
    // orientation mark: chamfer the corner at D/L / QR side
    translate([-rim_l, -rim, top]) rotate([0, 0, 45]) cube([8, 8, 4], center = true);
}
