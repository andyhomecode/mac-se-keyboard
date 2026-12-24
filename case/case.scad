// The case, outside shape only so far. The inside (switch plate, board, battery, screws) waits for the real parts.
//
// Proportions follow the ASK60 (public domain), a cut-down Apple Standard Keyboard: a slab of even thickness that curves
// up towards the back, on a smaller ribbed foot. Sizes in mm. x is to the right, y to the back, z up.

include <icons.scad>

show = "all";         // "body", or "collisions", which should come out empty

u = 19.05;            // key spacing
gap = 0.6;            // between the keys and the edge of the well
side = 15;            // frame left and right
lip = 7;              // frame in front
rear = 17;            // frame behind
thick = 20;           // of the slab, measured straight up
edge = 3;             // rounding
slope = 16.5;         // steepness at the back edge, in degrees; the front edge is level

keys = [["left", "magnifier", "right"],
        ["moon", "radar", "airport"],
        ["clipart", "toasters", "next", "trash"],
        ["happymac", "bomb", "sleep", "power"]];
knob_d = 22;
knob_h = 13;

foot_side = 11;       // how far the foot is set back
foot_rear = 6;

W = 4 * u + 2 * gap + 2 * side;
D = 4 * u + 2 * gap + lip + rear;
knob_shift = W / 4 - u;   // from the middle of its column to midway between the keys and the edge of the case
R = D / sin(slope);
function rise(y) = R - sqrt(R * R - y * y);      // height of the curve
function steep(y) = asin(y / R);

well_y = lip + gap + 2 * u;                      // middle of the keys
mid = steep(well_y);                             // slope there

// The rows follow the curve: each is flat, but tilted to match the case beside it. So the switch plate is
// four flat strips with a slight bend (row_step) between them, and row spacing is measured at the plate.
cap_sink = 4;                                    // bottom of the caps, below the case surface
plate_sink = 8.5;                                // top of the switch plate
row_step = u / (R + plate_sink) * 180 / PI;
function row_angle(row) = mid + (1.5 - row) * row_step;

platinum = [0.84, 0.83, 0.79];
keygray = [0.92, 0.91, 0.88];

// One solid, as a stack of rounded rectangles from front to back that shrink at both ends to round the edges.
module slab(n = 24, m = 8, c = 8) {
    ends = [for (i = [0:m]) 1 + 89 * i / m];                   // degrees around the edge
    st = concat([for (a = ends) [edge * (1 - cos(a)), edge * sin(a)]],
                [for (i = [1:n - 1]) [edge + i * (D - 2 * edge) / n, edge]],
                [for (i = [m:-1:0]) [D - edge * (1 - cos(ends[i])), edge * sin(ends[i])]]);
    k = 4 * (c + 1);
    pts = [for (s = st, q = [0:3], i = [0:c]) let (a = 90 * q + 90 * i / c, r = s[1])
        [(q == 0 || q == 3 ? W - edge : edge) + r * cos(a), s[0],
         rise(s[0]) + (q < 2 ? thick - edge : edge) + r * sin(a)]];
    last = len(st) - 1;
    polyhedron(pts, concat(
        [[for (i = [k - 1:-1:0]) i]],
        [[for (i = [0:k - 1]) last * k + i]],
        [for (s = [0:last - 1], i = [0:k - 1]) let (a = s * k + i, b = s * k + (i + 1) % k) each [[a, b, a + k], [b, b + k, a + k]]]));
}

module foot() {
    n = 20;
    y0 = edge + 2;
    y1 = D - foot_rear;
    intersection() {
        rotate([90, 0, 90]) linear_extrude(W)
            polygon(concat([[y0, 0], [y1, 0]], [for (i = [n:-1:0]) let (y = y0 + i * (y1 - y0) / n) [y, rise(y) + 4]]));
        translate([0, 0, -1]) linear_extrude(60) difference() {
            translate([foot_side, y0]) square([W - 2 * foot_side, y1 - y0]);
            // ribs, like the original's
            for (x = [foot_side + 4:3:W - foot_side - 4]) translate([x, y1 - 1]) square([1.2, 5]);
            for (y = [y0 + 20:3:y1 - 4], x = [foot_side - 1, W - foot_side - 1]) translate([x, y]) square([2, 1.2]);
        }
    }
}

// Put children on the curve at a key space, "sink" below the surface and tilted to match it
module at(col, row, sink = cap_sink) translate([W / 2 + (col - 1.5) * u, 0, thick + R]) rotate([row_angle(row), 0, 0])
    translate([0, 0, -R - sink]) children();

// One well for all the keys, going around the knob, with a floor that follows the curve
module well() intersection() {
    translate([W / 2, well_y, thick + rise(well_y)]) rotate([mid, 0, 0]) translate([0, 0, -30]) linear_extrude(60)
        offset(-1, $fn = 24) offset(1) offset(1.5, $fn = 24) offset(-1.5) difference() {
            square(4 * u + 2 * gap, center = true);
            translate([u + gap, gap]) square([2 * u, 3 * u]);
        }
    rotate([90, 0, 90]) linear_extrude(W) polygon(concat([[D, 90], [0, 90]],
        [for (i = [0:24]) let (y = i * D / 24) [y, thick - plate_sink + rise(y)]]));
}

module cap_body() hull() {
    linear_extrude(0.1) offset(1.2, $fn = 16) square(15.7, center = true);
    translate([0, 0, 9]) linear_extrude(0.1) offset(1.2, $fn = 16) square(12.4, center = true);
}

module cap(name) {
    color(keygray) cap_body();
    color("black") translate([0, 0, 9]) linear_extrude(0.15) icon2d(icon(name), 0.8);
}

module knob() translate([knob_shift, 0, 0]) at(3, 0.5, 0) {
    color(keygray) translate([0, 0, 0.8]) {
        linear_extrude(knob_h - 1) difference() {
            circle(d = knob_d, $fn = 96);
            for (a = [0:12:359]) rotate(a) translate([knob_d / 2 + 0.2, 0]) circle(d = 1.2, $fn = 12);
        }
        translate([0, 0, knob_h - 1]) cylinder(d1 = knob_d, d2 = knob_d - 2, h = 1, $fn = 96);
    }
    color("black") translate([-0.5, knob_d / 2 - 6, knob_h + 0.8]) cube([1, 4, 0.1]);
}

module case_body() {
    difference() {
        slab();
        well();
    }
    foot();
}

if (show != "collisions") color(platinum) case_body();
if (show == "collisions") {
    // caps against the case, at rest and pressed 4 mm
    intersection() {
        case_body();
        for (r = [0:3], c = [0:len(keys[r]) - 1], press = [0, 4]) at(c, r, cap_sink + press) cap_body();
    }
    // each row against the next, with either one pressed
    for (r = [0:2], p = [[0, 0], [4, 0], [0, 4]]) intersection() {
        at(0, r, cap_sink + p[0]) cap_body();
        at(0, r + 1, cap_sink + p[1]) cap_body();
    }
    // the knob against its neighbors
    intersection() {
        knob();
        for (k = [[2, 0], [2, 1], [3, 2]]) at(k[0], k[1]) cap_body();
    }
}
if (show == "all") {
    for (r = [0:3], c = [0:len(keys[r]) - 1]) at(c, r) cap(keys[r][c]);
    knob();
}
echo(str(W, " x ", D, " mm, ", thick + rise(D), " mm tall at the back"));
