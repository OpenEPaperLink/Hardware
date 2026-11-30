# Solum CC2630 Jigs by supaeasy

3D-printable flashing jigs for the Solum tags with a TI CC2630F128, which are
flashed over the CC2630's ROM serial bootloader (UART). OpenSCAD sources and
ready STLs. Firmware: [OEPL CC2630 firmware](https://github.com/ratsark/oepl-cc2630-firmware);
wiki pages: [7.5″ TG‐GR7500C](https://github.com/OpenEPaperLink/OpenEPaperLink/wiki/7.5%E2%80%B3-TG%E2%80%90GR7500C),
[4.2″ TG‐GR42](https://github.com/OpenEPaperLink/OpenEPaperLink/wiki/4.2%E2%80%B3-TG%E2%80%90GR42),
[2.9″ TG‐GR2900C](https://github.com/OpenEPaperLink/OpenEPaperLink/wiki/2.9%E2%80%B3-TG%E2%80%90GR2900C).

All three were printed and used to read and flash real tags. Dimensions come
from photos and caliper measurements of single tags, so check them against
yours; every measured value is a parameter at the top of the `.scad` file.

General wiring for all of them: adapter TXD → tag RXD, adapter RXD → tag TXD,
GND → GND, 3V3 → VDD/BAT connected last, and the bootloader pin (`D/L`,
`TI_DN`, DIO11) held on GND while the power comes on.

**Don't press on the case to get contact.** The displays break easily; the
contact pressure has to come from the plugs or the pogo springs.

## TG-GR7500C (7.5″) – Dupont jig

`TG-GR7500C/jig-dupont-tg7500c.scad` / `.stl`

A block that goes into the window on the back. Male Dupont plugs slide into
pockets for TXD, RXD, BAT, GND and TI_DN and are pushed down until the pins sit
on the pads. Print with the narrow end on the bed, no supports.

## TG-GR4200C (4.2″) – Dupont jig with fanned channels

`TG-GR4200C/jig-dupont-tg4200c.scad` / `.stl`

The 7 pads sit on a ~1.92 mm pitch, narrower than a 2.54 mm Dupont housing,
so the channels fan out: a narrow channel at the bottom guides each pin onto its
pad, the housings sit in pockets further up. Pad names are engraved next to the
pockets. Print the labelled top on the bed, no supports.

Known issue: the window depth (`depth`, 3.7 mm) was only roughly measured. On
the tag it was built for, the pins only reached the pads when the jig was
pressed hard. If yours behave the same, increase `depth` or `pin_len` a little
rather than pressing.

## TG-GR2900C (2.9″) – pogo-pin plug

`TG-GR2900C/jig-pogo-tg2900c.scad`, `jig-pogo-tg2900c.stl`, `gauge-pogo-tg2900c.stl`

The pad window sits inside the battery bay, with no room around it, and the
pads are on a 2.0 mm pitch. So this is a small plug (7.55 x 5.15 x 6 mm) for
1 mm pogo pins (2.5 mm travel) that goes into the window and rests on the PCB;
the springs provide the contact pressure, independent of the window depth.

```
   [TXD] [D/L]          [VDD]      (looking into the window, raised part of
   [ ? ] [RXD] [ ? ]    [GND]       the battery bay above; ? = RST / TEST)
```

The gauge sets the pin height: put the plug into the gauge (arrows pointing
the same way), push each pin in from the top until its spring is fully
compressed, fix it with a drop of superglue. The pins then stick out 1.3 mm at
rest. The outer pins are moved 0.35 mm towards the centre so every hole keeps a
printable wall. Print the tops on the bed, no supports.

![Previews: 7.5″, 4.2″, 2.9″](previews.png)
