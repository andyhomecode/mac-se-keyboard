// Rough mock-ups for choosing where the knob goes. Not for printing: the real case comes later.
// layout = "A" 14 keys, "B" 11 keys, "C" 12 keys with blank space under the knob.

include <icons.scad>

layout = "A";
u = 19.05;
margin = 9;         // case around the keys
back = 16;          // extra depth behind the keys, for the board and battery
front_h = 14;
back_h = 27;
platinum = [0.80, 0.80, 0.77];
keygray = [0.90, 0.90, 0.87];

pad = [["left", "magnifier", "right"],
       ["moon", "radar", "airport"],
       ["clipart", "toasters", "next"],
       ["happymac", "bomb", "sleep"]];

keys = layout == "A" ? [pad[0], pad[1], concat(pad[2], ["trash"]), concat(pad[3], ["watch"])]
     : layout == "B" ? [pad[0], ["moon", "radar", "airport", "clipart"], ["toasters", "next", "happymac", "sleep"]]
     : pad;
knob_row = layout == "B" ? 0 : 0.5;      // center of the knob, in key rows
knob_d = layout == "B" ? 15 : 22;
knob_shift = layout == "B" ? 0 : 3;      // to the right, to leave finger room beside the keys

nrows = len(keys);
W = 4 * u + 2 * margin;
D = nrows * u + 2 * margin + back;
tilt = atan((back_h - front_h) / D);

module box(r = 4) hull() for (x = [r, W - r], y = [r, D - r])
    translate([x, y, 0]) cylinder(r = r, h = y < D / 2 ? front_h : back_h, $fn = 32);

module on_top() translate([0, 0, front_h]) rotate([tilt, 0, 0]) children();

// middle of a key space
module at(col, row) translate([margin + (col + 0.5) * u, margin + (nrows - row - 0.5) * u, 0]) children();

module cap(name) {
    color(keygray) hull() {
        translate([0, 0, 0]) linear_extrude(0.1) offset(1.2, $fn = 16) square(15.7, center = true);
        translate([0, 0, 8]) linear_extrude(0.1) offset(1.2, $fn = 16) square(12.4, center = true);
    }
    color("black") translate([0, 0, 8]) linear_extrude(0.15) icon2d(icon(name), 0.8);
}

color(platinum) difference() {
    box();
    // well around the keys
    on_top() translate([0, 0, -3]) linear_extrude(20) for (r = [0:nrows - 1], c = [0:len(keys[r]) - 1])
        at(c, r) square(u + 1, center = true);
    // thin groove around the sides, and across the back of the top
    difference() {
        translate([-1, -1, 6]) cube([W + 2, D + 2, 0.8]);
        translate([1, 1, 5]) cube([W - 2, D - 2, 3]);
    }
    on_top() translate([margin, D - back + 1, -0.8]) cube([W - 2 * margin, 0.8, 5]);
}

on_top() {
    for (r = [0:nrows - 1], c = [0:len(keys[r]) - 1]) at(c, r) translate([0, 0, -2]) cap(keys[r][c]);
    at(3, knob_row) translate([knob_shift, 0, 0]) {
        color(keygray) difference() {
            cylinder(d = knob_d, h = 14, $fn = 96);
            for (a = [0:15:359]) rotate(a) translate([knob_d / 2, 0, 3]) cylinder(d = 1.2, h = 20, $fn = 12);
        }
        color("black") translate([-0.5, knob_d / 2 - 6, 14]) cube([1, 4.5, 0.15]);
    }
}
echo(str("layout ", layout, ": ", W, " x ", D, " mm"));
