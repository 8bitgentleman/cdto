// Renders the pictures for the assembly booklet. Not for printing.
// Usage: openscad -D 'scene="step1"' -D 'style="fixed"' -o out.png scenes.scad
include <../dollhouse_window.scad>

scene = "done_out";

RED = "#d62828"; BLUE = "#1d6fd1"; YEL = "#f2b705"; TAN = "#c9a26b"; GLUE = "#2bb24c"; INK = "#222222";
zw = ft + wl;                       // inside face of the wall
sash_z = ft + sash_play_z / 2;

module wall_slab() {
    color(TAN) translate([0, 0, ft]) linear_extrude(wl)
        difference() {
            square([Wf + 50, Hf + 50], center = true);
            square([opening_w * in, opening_h * in], center = true);
        }
}
module a_outer()  { color(RED) outer(); }
module a_inner_assembled() { color(BLUE) translate([0, 0, zw + it]) mirror([0, 0, 1]) inner_trim(); }
module a_sash_assembled(dz = 0, dy = 0) {
    color(YEL) translate([0, dy, sash_z + dz]) linear_extrude(sash_t) sash2d();
}
// arrow from p0 to p1
module arrow(p0, p1, r = 2.2) {
    v = p1 - p0; L = norm(v);
    b = acos(v[2] / L);
    c = (v[0] == 0 && v[1] == 0) ? 0 : atan2(v[1], v[0]);
    color(INK) translate(p0) rotate([0, b, c]) {
        cylinder(r = r, h = L - 14, $fn = 16);
        translate([0, 0, L - 14]) cylinder(r1 = r * 3.4, r2 = 0, h = 14, $fn = 16);
    }
}
// thin guide lines from part corners to where they land
module guides(pts, z0, z1) {
    for (p = pts) color("#888888") translate([p[0], p[1], min(z0, z1)]) cylinder(r = 0.6, h = abs(z1 - z0), $fn = 8);
}
// casement leaves (yellow), optionally swung open about their hinge pins
module cas_leaves(open_l = 0, open_r = 0, dz = 0) {
    zc = sz0 + csash_t / 2;
    for (sx = [-1, 1]) {
        ang = sx < 0 ? open_l : -open_r;
        xp = sx * (Ws1/2 - c_side - pin_in);
        color(YEL) translate([xp, 0, zc + dz]) rotate([0, ang, 0]) translate([-xp, 0, -csash_t/2]) leaf(sx);
    }
}
// "outside" scenes are turned around so the outside faces the viewer
module outside_view() { rotate([0, 180, 0]) children(); }

if (scene == "parts_fixed") {
    translate([-60, 0, 0]) color(RED) outer();
    translate([ 60, 0, 0]) color(BLUE) inner_trim();
}
if (scene == "parts_casement") {   // A arrives with its sashes already fitted
    translate([-60, 0, 0]) outside_view() { color(RED) outer(); cas_leaves(); color(YEL) head_stop_assembled(); }
    translate([ 60, 0, 0]) color(BLUE) inner_trim();
}
// test fit: A goes in with no glue, then comes back out
if (scene == "testfit") outside_view() {
    wall_slab();
    translate([0, 0, -30]) { a_outer(); if (style == "casement") { cas_leaves(); color(YEL) head_stop_assembled(); } }
    arrow([Wf/2 + 12, 20, -46], [Wf/2 + 12, 20, -4], 2.8);
    arrow([Wf/2 + 12, -20, -4], [Wf/2 + 12, -20, -46], 2.8);
}
// tape holds both trims to the wall while the glue dries
module tape_strips(z, dir) {
    for (p = [[0, Hf/2], [0, -Hf/2], [Wf/2, 0], [-Wf/2, 0]])
        color("#e8d9a8") translate([p[0], p[1], z]) rotate([0, 0, p[0] == 0 ? 90 : 0]) cube([40, 14, 1.2], center = true);
}
if (scene == "tape") {
    wall_slab(); color(RED) outer(); a_inner_assembled();
    tape_strips(zw + it + 0.6);
}
if (scene == "parts_sliding") {
    translate([-105, 0, 0]) color(RED) outer();
    translate([   0, 0, 0]) color(YEL) sash();
    translate([ 105, 0, 0]) color(BLUE) inner_trim();
}
if (scene == "step1") outside_view() {
    wall_slab();
    translate([0, 0, -50]) { a_outer(); if (style == "casement") { cas_leaves(); color(YEL) head_stop_assembled(); } }
    guides([for (x=[-1,1], y=[-1,1]) [x*(Wf/2-6), y*(Hf/2-6)]], -50 + ft, ft);
    arrow([Wf/2 + 12, 0, -46], [Wf/2 + 12, 0, -4], 2.8);
}
if (scene == "step2") {     // inside view, sash goes in
    wall_slab();
    color(RED) outer();
    a_sash_assembled(dz = 45);
    guides([for (x=[-1,1], y=[-1,1]) [x*sash_w/2, sash_yc + y*sash_h/2]], sash_z + 45, sash_z);
    arrow([Wf/2 + 12, 0, zw + 45], [Wf/2 + 12, 0, zw + 4], 2.8);
}
// glue dots ~4 mm in from the trim edge, on the band that always touches the wall
module glue_dots(z) {
    dw = Wf - 8; dh = Hf - 8; n = 4; m = 6;
    color(GLUE) for (i = [0 : n]) for (s = [-1, 1]) {
        translate([-dw/2 + i * dw / n, s * dh/2, z]) cylinder(r = 2.2, h = 1.6, $fn = 20);
    }
    color(GLUE) for (j = [1 : m - 1]) for (s = [-1, 1]) {
        translate([s * dw/2, -dh/2 + j * dh / m, z]) cylinder(r = 2.2, h = 1.6, $fn = 20);
    }
}
if (scene == "step_glue_a") {   // glue on the back of the outer piece (flat side that touches the wall)
    color(RED) outer();
    if (style == "casement") translate([0, 0, 0]) { cas_leaves(); color(YEL) head_stop_assembled(); }
    glue_dots(ft - 0.2);
}
if (scene == "step3") {     // glue on the inner trim (lip up)
    color(BLUE) inner_trim();
    glue_dots(it - 0.2);
}
if (scene == "step4") {     // inner trim goes on from the inside
    wall_slab();
    color(RED) outer();
    if (style == "sliding") a_sash_assembled();
    if (style == "casement") { cas_leaves(); color(YEL) head_stop_assembled(); }
    translate([0, 0, 50]) a_inner_assembled();
    guides([for (x=[-1,1], y=[-1,1]) [x*(Wf/2-8), y*(Hf/2-8)]], zw + 50, zw);
    arrow([Wf/2 + 12, 0, zw + 46], [Wf/2 + 12, 0, zw + 4], 2.8);
}
if (scene == "done_out") outside_view() {
    wall_slab(); color(RED) outer();
    if (style == "sliding") a_sash_assembled();
    a_inner_assembled();
}
if (scene == "done_in") {
    wall_slab(); color(RED) outer();
    if (style == "sliding") a_sash_assembled();
    a_inner_assembled();
}

if (scene == "step3_casement") outside_view() {    // sashes drop in from the outside
    wall_slab(); color(RED) outer(); a_inner_assembled();
    cas_leaves(dz = -48);
    guides([for (sx=[-1,1], sy=[-1,1]) [sx*(Ws1/2 - c_side - pin_in), sy*Hs1/2*0.9]], -48 + sz0, sz0);
    arrow([Wf/2 + 12, 0, -44], [Wf/2 + 12, 0, -4], 2.8);
}
if (scene == "done_out_casement") outside_view() {
    wall_slab(); color(RED) outer(); a_inner_assembled();
    cas_leaves(open_l = 65); color(YEL) head_stop_assembled();
}

// close-up cut through a hinge: frame (red) and left sash (yellow) cut along the pin axis, seen from the side
if (scene == "hinge_top" || scene == "hinge_bottom") {
    xp = -(Ws1/2 - c_side - pin_in);
    intersection() {
        union() { color(RED) outer(); cas_leaves(); }
        translate([-300, -300, -10]) cube([300 + xp, 600, 60]);
    }
}
