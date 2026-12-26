// The console: a little Mac SE with a keyboard pushed up against it, as five printed parts, and stand-ins for what goes inside.
// See CONSOLE.md. A DRAFT from drawings: measure the real parts before printing anything. Sizes in mm. x is to the right, y to the back, z up.
//
//   openscad -D 'show="housing"' -o housing.stl case/console.scad       one part, where it goes. console-mockup/build.py does them all.
//   -D 'hit=["housing","board"]'                                        where two of them collide, which should come out empty

show = "all";
hit = [];
cut = false;                       // leaves only the right half

// What goes in it
glass = [129, 72.8];               // the panel's outline
panel_deep = 10.6;                 // with the threaded posts on its back
panel_posts = [117, 61];           // how far apart those are
lit = [88.3, 59];                  // the picture
black = 2;                         // and this much black around it
board = 50;
board_holes = 45.1;
board_y = 51.9;                    // its middle. Its sockets are just behind the skirt's front, and its USB-C edge just inside the back wall, so the base still drops straight down
board_up = 5;                      // off the floor
port = [15, 9];                    // the opening for a cable: a plug's body goes in, since the board's port is 4 mm inside
u = 19.05;                         // one key to the next
switch_under = 5;                  // a switch below its plate, and then its pins
switch_pins = 3.3;
encoder = [12, 12, 6.5];           // turned a quarter, so its pins are at the left and right, halfway up the slope

// The Mac. The proportions are a Mac SE's at 55%, made shorter and shallower
W = 134.2;                         // the glass, 0.4 of play and two walls
wall = 2.4;
foot = 24.9;                       // the bottom of its front, just over the keyboard
frame = (W - lit.x) / 2;           // around the picture, the same on all four sides (Andy)
under = frame - (glass.y - lit.y) / 2;                          // from the bottom of the front to the glass
over = under;
lean = 5.5;
P = under + glass.y + over;        // the front, along its slope
H = foot + P * cos(lean);
D = 82.4;                          // as shallow as the computer allows, lying flat with its port at the back
tuck = 19.6;                       // how far the skirt is set back
Wh = W - 1.6;                      // the housing, a hair narrower than the front
thick = 22.9;                      // of the front, with its sides
inset = 8.7;                       // how far in the glass is
bevel = 10.6;                      // how wide the slope around it is
soft = 1.6;                        // rounding of the edges
seat = inset + panel_deep;         // where the bracket goes
hand = 54.5;                       // the handle: how wide, and where the bar is
bar = [38, 58];
slant = 18;                        // how far from the back the slanted corner starts

// Skirt
skirt = 4;                         // its wall
groove = 2.5;
rib = 3.9;                         // about this from one groove to the next

// Keyboard
out = 50;                          // how far it comes out in front, and goes in under
in = 19;
front = 17;                        // how high it is in front, and at the Mac
back = 23.3;
split = 8;                         // where its top comes off
floor_ = 3;
tilt = atan2(back - front, out - 1);
mid = 26.55;                       // middle of the keys, along the slope
plate_sink = 4.2;
wheel_x = 46.8;

// Screws: M3 into brass inserts
insert_d = 4;                      // the hole. Try it in a test block
insert_deep = 6.5;
boss = 8.4;
bracket_x = 45;                    // bracket to front: on both sides, over the glass and under it
bracket_z = [under - 0.4 - boss / 2, under + glass.y + 0.4 + boss / 2];
handle_x = 22;                     // under the handle, into the bracket
handle_z = H - 23.8;
base_at = [[57.8, 28.2], [57.8, D - 8.4]];        // base to housing, and base to the keyboard's top, on both sides
top_at = [[57, -43.4], [57, 11.5]];

$fn = 32;
e = 0.01;

function fy(y, z) = y * cos(lean) + z * sin(lean);              // from the front's own directions to the desk's
function fz(y, z) = foot + z * cos(lean) - y * sin(lean);
module face() translate([0, 0, foot]) rotate([-lean, 0, 0]) children();
module deck() translate([0, -out, front]) rotate([tilt, 0, 0]) children();
module side(w) rotate([90, 0, 90]) linear_extrude(w, center = true) children();
module rounded(points, w, r) minkowski() {
    side(w - 2 * r) offset(delta = -r) polygon(points);
    sphere(r, $fn = 20);
}
module both() for (k = [-1, 1]) scale([k, 1, 1]) children();
module plate(w, h, r) offset(r) square([w - 2 * r, h - 2 * r], center = true);
module upright(w, h, r, z, deep = e) translate([0, 0, z]) rotate([90, 0, 0]) translate([0, 0, -deep]) linear_extrude(deep) plate(w, h, r);   // facing you

top0 = fy(thick, P);
function high(y) = H - 2.7 - (y - top0) * 0.107;                // the housing's top slopes down to the back
low = foot - 1.6;                                               // where the skirt begins
scoop_floor = H - 32.2;
scoop = [[bar[0], scoop_floor], [bar[0], high(bar[0]) - 11.5], [bar[1], high(bar[1]) - 7.1], [bar[1], 200], [140, 200], [140, scoop_at(140)]];
function scoop_at(y) = scoop_floor - (y - bar[0]) * 0.0587;

// ---- The printed parts

module front() {
    middle = under + glass.y / 2;
    hole = lit + [2, 2] * black;
    difference() {
        face() difference() {
            minkowski() {
                translate([-W / 2 + soft, soft, soft]) cube([W - 2 * soft, thick - 2 * soft, P - 2 * soft]);
                sphere(soft, $fn = 20);
            }
            hull() { upright(hole.x + 2 * bevel, hole.y + 2 * bevel, 4.4, middle, 0.02); translate([0, inset, 0]) upright(hole.x, hole.y, 2.2, middle); }
            translate([0, -5, 0]) upright(hole.x + 2 * bevel, hole.y + 2 * bevel, 4.4, middle, 5.01);
            difference() {
                translate([-(glass.x + 0.4) / 2, inset, wall]) cube([glass.x + 0.4, 40, P - 2 * wall]);
                both() for (z = bracket_z) translate([bracket_x, seat, z]) rotate([90, 0, 0]) cylinder(d = boss, h = 20);      // the glass sits between these
            }
            both() for (z = bracket_z) translate([bracket_x, seat + e, z]) rotate([90, 0, 0]) cylinder(d = insert_d, h = insert_deep);
        }
    }
    both() translate([35, 0, 0]) side(10)                       // hooks that drop in behind the skirt
        polygon([[20, 23.1], [20, 25.1], [26.6, 24.6], [26.6, 18.6], [24.1, 18.6], [24.1, 22.65]]);
}

module bracket() difference() {
    union() {
        face() difference() {
            translate([-62.5, seat, bracket_z[0] - 5]) cube([125, 3, bracket_z[1] - bracket_z[0] + 10]);
            translate([-52, seat - 1, under + 12]) cube([104, 5, 45]);      // the panel's cables
            for (x = [-1, 1], z = [-1, 1]) translate([x * panel_posts.x / 2, seat - 1, under + glass.y / 2 + z * panel_posts.y / 2]) rotate([-90, 0, 0]) cylinder(d = 2.8, h = 5);
            both() for (z = bracket_z) translate([bracket_x, seat - 1, z]) rotate([-90, 0, 0]) cylinder(d = 3.4, h = 5);
        }
        both() translate([handle_x, bar[0] - wall - 0.1 - 7.6, handle_z]) rotate([-90, 0, 0]) cylinder(d = boss + 0.6, h = 7.6);
    }
    both() translate([handle_x, bar[0] - wall, handle_z]) rotate([90, 0, 0]) cylinder(d = insert_d, h = insert_deep);
}

module grooves(long, h, open, plain = 0) {                                 // cuts along x, into +y, every other one going through, with none in the middle if it's to be plain
    room = long - 2 * 5;
    n = round((room / rib - 0.4) / 2) * 2 + 1;
    step = room / (n - 0.6);
    for (k = [0:n - 1]) if (plain == 0 || abs(-room / 2 + (k + 0.2) * step) > plain / 2) translate([-room / 2 + k * step, 0, 0]) {
        translate([0, -1, -1]) cube([step * 0.4, 1 + groove, h + 1]);
        if (open && k % 2) translate([0, -1, 4]) cube([step * 0.4, 20, h - 8]);
    }
}

port_z = floor_ + board_up + 1.6 + 1.6;                         // the middle of the board's port
module housing() {
    prof = [[fy(thick, 0.6), low], [top0, high(top0)], [D - slant, high(D - slant)], [D, scoop_at(D)], [D, low]];
    difference() {
        union() {
            difference() {
                rounded(prof, Wh, soft);
                difference() {
                    side(Wh - 2 * wall) offset(delta = -wall) polygon([[0, -10], [0, high(0)], prof[2], prof[3], [D, -10]]);
                    side(hand + 2 * wall) { offset(delta = wall) polygon(scoop); translate([bar[0] - wall, scoop_floor]) square([bar[1] - bar[0] + 2 * wall, 100]); }
                }
            }
            difference() {                                      // the skirt
                union() {
                    linear_extrude(low) translate([0, (tuck + D) / 2]) plate(Wh, D - tuck, 1.4);
                    translate([-Wh / 2 + 1.2, 25, low - 3]) cube([Wh - 2.4, D - 26.2, 6]);
                }
                translate([-Wh / 2 + skirt, tuck + skirt, -1]) cube([Wh - 2 * skirt, D - tuck - 2 * skirt, 60]);
                translate([-Wh / 2 + skirt, 0, -1]) cube([Wh - 2 * skirt, tuck + skirt + 1, floor_ + 1.2]);      // the base goes through under its front
                translate([-60, 0, 22.3]) cube([120, tuck + skirt + 1, 20]);
                translate([-Wh / 2 - 1, 0, 22.3]) cube([Wh + 2, 24.2, 20]);
                translate([-22, 0, 0]) cube([44, 30, 16]);      // wires
                translate([0, D, 0]) rotate(180) grooves(Wh, low, true, port.x + 6);
                for (k = [-1, 1]) translate([k * Wh / 2, (tuck + D) / 2, 0]) rotate(k * 90) grooves(D - tuck, low, true);
            }
            intersection() {
                both() for (p = base_at) translate([p.x, p.y, floor_ + 0.2]) {
                    hull() { cylinder(d = boss, h = 12); translate([1, p.y < 60 ? -4.5 : 0, 0]) cube([4, 4.5, 12]); }        // tied into the corner
                    translate([0, 0, 12]) hull() { cylinder(d = boss, h = e); translate([4, p.y < 60 ? -4 : 3.5, 0]) cube([1, 0.5, 7]); }
                }
                translate([-Wh / 2 + 3, 0, 0]) cube([Wh - 6, D - 3, 40]);
            }
        }
        side(hand) polygon(scoop);
        both() for (p = base_at) translate([p.x, p.y, 0]) cylinder(d = insert_d, h = floor_ + 0.2 + insert_deep);
        both() translate([handle_x, bar[0] - 10, handle_z]) rotate([-90, 0, 0]) cylinder(d = 3.4, h = 12);
        for (k = [-4:4]) translate([k * 4.36 - 0.93, 0, 0]) {   // vents under the handle
            translate([0, bar[0] - 4, scoop_floor + 2.2]) cube([1.86, 6, 12.3]);
            translate([0, bar[0] + 4, scoop_floor - 12]) cube([1.86, D - slant - bar[0] - 3, 14]);
        }
        translate([0, D + 1, port_z]) rotate([90, 0, 0]) linear_extrude(skirt + 2) plate(port.x, port.y, 3);
    }
}

kb = [[-out, 1.8], [-out, front], [-1, back], [in, back - 3.5], [in, 1.8]];
module kb_solid() rounded(kb, W, 1.4);
module kb_inside() side(W - 7) intersection() { offset(delta = -wall) polygon([[-out, -9], kb[1], kb[2], kb[3], [in, -9]]); translate([-100, floor_]) square(200); }
module kb_wires() translate([-22, 10, floor_]) cube([44, 12, 13 - 0]);

module base() difference() {
    union() {
        difference() {
            kb_solid();
            kb_inside();
            translate([-100, -100, split]) cube(200);
            kb_wires();
        }
        translate([-62, -out + 4, 0]) cube([124, out - 4 + D - skirt - 0.4, floor_]);
        for (x = [-1, 1], y = [-1, 1]) translate([x * board_holes / 2, board_y + y * board_holes / 2, 0]) cylinder(d = 6, h = floor_ + board_up);
    }
    for (x = [-1, 1], y = [-1, 1]) translate([x * board_holes / 2, board_y + y * board_holes / 2, floor_ - 1]) cylinder(d = 2.1, h = 9);
    both() for (p = concat(base_at, top_at)) translate([p.x, p.y, -e]) { cylinder(d = 3.4, h = 9); cylinder(d1 = 6.6, d2 = 3.4, h = 1.7); }
}

module keytop() difference() {
    union() {
        difference() {
            kb_solid();
            difference() {
                kb_inside();
                deck() translate([-1.5 * u - 0.8 - 1.6, mid - u - 0.8 - 1.6, -plate_sink - 1.5]) cube([3 * u + 4.8, 2 * u + 4.8, 20]);
            }
            translate([-100, -100, -200 + split + 0.1]) cube(200);
            kb_wires();
        }
        intersection() {
            kb_solid();
            both() for (p = top_at) translate([p.x, p.y, floor_ + 0.2]) cylinder(d = boss, h = 40);
        }
    }
    deck() {
        translate([-1.5 * u - 0.8, mid - u - 0.8, -plate_sink]) cube([3 * u + 1.6, 2 * u + 1.6, 20]);
        for (x = [-1:1], y = [-0.5, 0.5]) translate([x * u - 7, mid + y * u - 7, -20]) cube([14, 14, 30]);
        both() translate([wheel_x, mid, -20]) cylinder(d = 7.2, h = 40);
    }
    both() for (p = top_at) translate([p.x, p.y, 0]) cylinder(d = insert_d, h = floor_ + 0.2 + insert_deep);
}

// ---- Stand-ins for the bought ones

module panel() face() translate([0, inset + 0.05, under + glass.y / 2]) {
    upright(glass.x, glass.y, 4, 0, 5.6);
    translate([0, 5.5, 0]) upright(93, 58, 3, 0, 2.3);
    for (x = [-1, 1], z = [-1, 1]) translate([x * panel_posts.x / 2, 5.5, z * panel_posts.y / 2]) rotate([-90, 0, 0]) cylinder(d = 5, h = panel_deep - 5.6);
}
module on_board() translate([0, board_y, floor_ + board_up + 0.05]) children();
module board() on_board() difference() { linear_extrude(1.6) plate(board, board, 2); for (x = [-1, 1], y = [-1, 1]) translate([x, y] * board_holes / 2) translate([0, 0, -1]) cylinder(d = 2.7, h = 4); }
module sockets() on_board() translate([0, 0, 1.6]) {            // its tall parts: network, USB, Wi-Fi, two ribbon connectors, USB-C
    translate([-19, -26.5, 0]) cube([16, 21, 13.5]);
    translate([-1, -27.5, 0]) cube([6, 19, 14]);
    translate([6.3, -25, 0]) cube([13.4, 17, 2.4]);
    translate([0, 26.2, 1.6]) rotate([90, 0, 0]) { linear_extrude(8) difference() { plate(9, 3.2, 1.5); plate(8.3, 2.5, 1.2); } linear_extrude(7) square([6.7, 0.7], center = true); translate([0, 0, 7]) linear_extrude(1) plate(9, 3.2, 1.5); }
    for (x = [-19, -10]) translate([x, 2, 0]) cube([4, 22, 5.5]);
}
module pins() on_board() translate([0, 0, 1.6]) for (x = [-1, 1]) translate([x * 22.3 - 2.5, -18, 0]) cube([5, 33, 8.5]);
module plug() translate([0, board_y + 26.5, port_z]) rotate([-90, 0, 0]) linear_extrude(22) plate(12.4, 6.6, 2);           // the body of a USB-C plug, all the way in. Only for the check
module weight() both() translate([31.5, 28, floor_ + 0.05]) cube([18, 44, 15]);
module switches() deck() for (x = [-1:1], y = [-0.5, 0.5]) translate([x * u, mid + y * u, -plate_sink]) {
    translate([-6.9, -6.9, -switch_under]) cube([13.8, 13.8, switch_under + 1]);
    hull() { translate([-7.8, -7.8, 0.02]) cube([15.6, 15.6, 1]); translate([-5.5, -5.5, 6]) cube([11, 11, 0.6]); }
    for (p = [[-3.8, 2.5], [2.5, 5]]) translate([p.x, p.y, -switch_under - switch_pins]) cylinder(d = 1.5, h = 4);
}
module encoders() deck() both() translate([wheel_x, mid, 0]) {
    translate([-encoder.x / 2, -encoder.y / 2, -wall - 0.05 - encoder.z]) cube(encoder);
    translate([0, 0, -wall - 1]) cylinder(d = 6.9, h = 6.5);
    cylinder(d = 6, h = 11);
    for (p = [[-7, -2.5], [-7, 0], [-7, 2.5], [7, -2.5], [7, 2.5]]) translate([p.x, p.y, -wall - encoder.z - 3.5]) cylinder(d = 1, h = 5);
}
module insert(d = 3, long = 5) difference() { cylinder(d = d + 1.4, h = long); translate([0, 0, -1]) cylinder(d = d - 0.1, h = 9); }     // into +z
module screw(long, d = 3, flat = false) { translate([0, 0, -e]) cylinder(d = d - 0.2, h = long); if (flat) cylinder(d1 = 6, d2 = d - 0.2, h = 1.6); else translate([0, 0, -d * 0.6]) cylinder(d = d * 1.85, h = d * 0.6); }   // its point toward +z

module inserts_front() face() both() for (z = bracket_z) translate([bracket_x, seat, z]) rotate([90, 0, 0]) insert();
module inserts_bracket() both() translate([handle_x, bar[0] - wall - 0.1, handle_z]) rotate([90, 0, 0]) insert();
module inserts_housing() both() for (p = base_at) translate([p.x, p.y, floor_ + 0.2]) insert();
module inserts_keytop() both() for (p = top_at) translate([p.x, p.y, floor_ + 0.2]) insert();
module screws_bracket() face() {
    both() for (z = bracket_z) translate([bracket_x, seat + 3, z]) rotate([90, 0, 0]) screw(8);
    for (x = [-1, 1], z = [-1, 1]) translate([x * panel_posts.x / 2, seat + 3, under + glass.y / 2 + z * panel_posts.y / 2]) rotate([90, 0, 0]) screw(7, 2.5);
}
module screws_handle() both() translate([handle_x, bar[0], handle_z]) rotate([90, 0, 0]) screw(8);
module screws_base() both() for (p = concat(base_at, top_at)) translate([p.x, p.y, 0]) screw(8, flat = true);

module part(name) {
    if (name == "front") front();
    if (name == "bracket") bracket();
    if (name == "housing") housing();
    if (name == "base") base();
    if (name == "keytop") keytop();
    if (name == "panel") panel();
    if (name == "board") board();
    if (name == "sockets") sockets();
    if (name == "pins") pins();
    if (name == "plug") plug();
    if (name == "weight") weight();
    if (name == "switches") switches();
    if (name == "encoders") encoders();
    if (name == "inserts_front") inserts_front();
    if (name == "inserts_bracket") inserts_bracket();
    if (name == "inserts_housing") inserts_housing();
    if (name == "inserts_keytop") inserts_keytop();
    if (name == "screws_bracket") screws_bracket();
    if (name == "screws_handle") screws_handle();
    if (name == "screws_base") screws_base();
}
module half() if (cut) intersection() { children(); translate([0, -500, -500]) cube(1000); } else children();

if (len(hit) == 2) intersection() { part(hit[0]); part(hit[1]); }
else if (show == "all") for (name = ["front", "bracket", "housing", "base", "keytop", "panel", "board", "sockets", "pins", "weight", "switches", "encoders"]) half() part(name);
else half() part(show);
echo(tall = H, deep = D + out, front = P, screen = under + glass.y / 2, back = scoop_at(D), top = high(D - slant), top0 = top0);
