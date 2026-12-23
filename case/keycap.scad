// One keycap, drawn as it prints: face down, stem up.
// Printed as two parts at the same spot: the black icon (first layer only), then the gray cap over it.
// build.py exports both. Sizes in mm.

include <icons.scad>

name = "happymac";    // which icon, from icons.scad
rows = icon(name);    // build.py replaces this for the 32 x 32 test
icon_size = 12.8;     // the longest side of the icon: 0.8 a pixel at 16, 0.4 at 32
part = "both";        // "cap", "icon" or "both" (preview)

base = 18.1;          // width at the open end; keys are 19.05 apart
top = 14.8;           // width of the face
height = 9;
corner = 1.2;
bevel = 0.3;          // on the face edge, also hides first-layer squish
wall = 1.4;
face = 1.6;           // thickness of the face
icon_depth = 0.2;     // must equal the first layer height, so there's one filament change

// Fit on the switch. If the cap is too tight, raise stem_gap; if it falls off, lower it.
stem_gap = 0.10;      // added to each slot's width
stem_d = 5.5;
stem_recess = 1.5;    // how far the stem stops short of the open end
stem_depth = 4.2;

px = icon_size / max(len(rows), len(rows[0]));

module rsquare(w, r) offset(r, $fn = 32) square(w - 2 * r, center = true);
module slab(w, r, z) translate([0, 0, z]) linear_extrude(0.01) rsquare(w, r);

module shell() {
    difference() {
        hull() {
            slab(top - 2 * bevel, corner, 0);
            slab(top, corner, bevel);
            slab(base, corner, height - 0.01);
        }
        hull() {
            slab(top - 2 * wall, corner, face);
            slab(base - 2 * wall, corner, height + 0.01);
        }
    }
}

module stem() {
    end = height - stem_recess;
    difference() {
        translate([0, 0, face - 0.1]) cylinder(d = stem_d, h = end - face + 0.1, $fn = 64);
        translate([0, 0, end - stem_depth]) linear_extrude(stem_depth + 1) {
            square([4.0 + stem_gap, 1.3 + stem_gap], center = true);
            square([1.1 + stem_gap, 4.0 + stem_gap], center = true);
        }
    }
}

// Mirrored because the face is down on the bed.
module icon_part(depth = icon_depth) linear_extrude(depth) mirror([1, 0]) icon2d(rows, px);

module cap_part() difference() {
    union() { shell(); stem(); }
    translate([0, 0, -1]) icon_part(icon_depth + 1);
}

if (part != "icon") color("gainsboro") cap_part();
if (part != "cap") color("black") icon_part();
