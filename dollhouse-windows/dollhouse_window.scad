// =====================================================================
//  Parametric dollhouse window  (outer window + inner trim + sash)
//
//  All sizes you'll want to change are in INCHES in the first sections.
//  Open this in OpenSCAD -> Window > Customizer for sliders, or use
//  export_stl.sh / make_print_files.py to export from the command line.
//
//  How it fits together (cross-section through the wall):
//
//     room                                         outside
//   ┌────────┐ inner trim                      ┌───────────────┐ outer window
//   │ flange │──lip──┐   wall   ┌──────────────┤ flange+sleeve │
//   └────────┘       └──────────┴──────────────┴───────────────┘
//
//  * OUTER piece (A): wide trim flange (hides the gap + any rough cut edges),
//                     a sleeve that goes through the wall, and the window
//                     frame / muntins.
//  * INNER TRIM  (B): same flange look for inside the room, plus a short lip
//                     with crush ribs that grips inside the sleeve. A and B
//                     clamp the wall between them like a sandwich; glue makes
//                     it permanent.
//  * SASH        (C): sliding: the lower window. casement: two hinged sashes.
//  * HEAD STOP   (D): casement only. A small strip that presses into the gap
//                     above the hinged sashes so they cannot be lifted out.
//
//  Print each part flat, visible face down. No supports needed.
// =====================================================================

/* [What to export] */
// Which piece to show / export
part = "outer";            // [outer, inner_trim, sash, head_stop, hole_block, preview]
// fixed = non-moving window, casement = two hinged sashes, sliding = movable lower sash
style = "fixed";           // [fixed, casement, sliding]

/* [Opening in the wall (inches)] */
// Width of the hole. Nominal 3".
opening_w = 3;
// Height of the hole. Nominal 5".
opening_h = 5;
// Wall thickness (true 1/2" chip board)
wall = 0.5;

/* [Trim / frame (inches)] */
// How far the trim sticks out past the hole onto the siding.
flange_w = 0.375;
// How far the trim sticks out from the wall (thickness of the trim)
flange_t = 0.125;
// Width of the visible frame inside the sleeve
frame_w = 0.2;
// Bevel the outer edge of the trim (prints without supports)
beveled_trim = true;

/* [Hand-cut hole tolerance (inches, TOTAL per dimension)] */
// How much SMALLER than nominal a hole might be. The sleeve is rigid, so this is the hard limit: be generous.
hole_under = 0.125;
// How much BIGGER than nominal a hole might be. Only used for test blocks and springs; the trim hides up to ~1/2".
hole_over = 0.125;
// Chamfer on the four outside corners of the sleeve, mm (clears rounded / out-of-square hole corners)
sleeve_chamfer = 2.0;
// 45-degree lead-in on the far end of the sleeve, mm
sleeve_lead = 1.0;

/* [Optional centring springs (off by default)] */
// Springs on the sleeve that centre the window in an oversize hole. OFF: the A+B sandwich and the trim do the job.
tabs = false;
// Spring pairs along each top/bottom face
tabs_x = 1;
// Spring pairs along each left/right face
tabs_y = 1;
// Spring arm thickness, mm. The arm bends sideways, in the layer plane.
spring_t = 1.0;
// Longest spring arm, mm (shortened automatically on small faces)
spring_len = 28;
// Most an arm may bend, mm
spring_max_flex = 4.0;
// Height of the grip bump on each arm tip, mm
bump_h = 1.2;
// Air gap under each arm so it is not welded to the flange (>= 1 layer; snap free before use), mm
spring_zgap = 0.3;
// Extra bend at the largest hole so the springs still press, mm
spring_preload = 0.3;

/* [Casement (hinged) windows] */
// Panes high in each hinged sash (each sash is 1 pane wide)
cas_rows = 3;
// Thickness of the front frame for casement windows (needs room around the hinge holes), mm
cas_t = 6.0;
// Hinge pin diameter, mm
pin_d = 2.6;
// Hinge hole diameter minus pin diameter, mm
hole_clear = 0.7;
// Width of the 45-degree stop ledge the closed sashes rest against, mm (max cas_t - recess depth = 1.4)
ledge_w = 1.4;
// Gap between the hinge edge of a sash and the side of the recess, mm
c_side = 0.7;
// Gap between the two sashes, mm
m_gap = 0.8;
// Clearance per end between the head stop strip and the recess (lower = tighter press), mm
keeper_fit = 0.1;

/* [Panes] */
// Panes across
cols = 2;
// Panes high (per sash, so 2 = "2 over 2" when style=sliding)
rows = 2;
// Muntin (grid bar) width, inches
bar = 0.07;
// Sash outer rail width, inches
rail = 0.1;
// Center (meeting) rail width, inches
mid_rail = 0.12;

/* [Fit / printer tuning (millimetres)] */
// Extra clearance per side so the sleeve enters the smallest hole
fit_margin = 0.2;
// Sleeve wall thickness
sleeve_t = 2;
// Sleeve stops this far short of the inside wall face (so the inner trim always sits flat)
sleeve_short = 1.0;
// Sash plate thickness (sliding)
sash_t = 2.4;
// Side-to-side clearance for the sliding sash (each side)
sash_play_xy = 0.4;
// Front-to-back clearance for the sliding sash
sash_play_z = 0.4;
// Clearance between inner-trim lip and sleeve (each side)
lip_fit = 0.25;
// How far the crush ribs stand off the lip. Ribs grip when lip_rib_h > lip_fit.
lip_rib_h = 0.35;
// Crush ribs per long side of the lip (short sides get one fewer)
lip_ribs = 3;
// Lip depth for fixed and casement windows (sliding computes its own), mm
lip_depth = 6;
// Thickness of inner trim flange, inches
inner_t = 0.1;
// Engrave "A ^ TOP" / "B" on the hidden back faces
labels = true;
// Engraving depth, mm
label_d = 0.4;

/* [Preview only] */
// Slide the sash up this many mm (preview)
sash_raise = 0;
// Cut away half so you can see inside (preview)
cutaway = true;

/* [Hidden] */
$fn = 24;
in = 25.4;
gap = hole_under / 2;                    // per-side clearance for the smallest hole
eps = 0.01;

// ---------- derived dimensions (all mm) ----------
Wo = (opening_w - 2*gap) * in - 2*fit_margin - (tabs ? 2*(spring_t + bump_h) : 0);          // sleeve outside
Ho = (opening_h - 2*gap) * in - 2*fit_margin - (tabs ? 2*(spring_t + bump_h) : 0);
Wi = Wo - 2*sleeve_t;                    // sleeve inside (the hollow)
Hi = Ho - 2*sleeve_t;
Wv = Wo - 2*frame_w*in;                  // see-through view
Hv = Ho - 2*frame_w*in;
Wf = (opening_w + 2*flange_w) * in;      // outer trim size
Hf = (opening_h + 2*flange_w) * in;
is_cas = (style == "casement");
ft = is_cas ? max(flange_t * in, cas_t) : flange_t * in;
wl = wall * in;
it = inner_t * in;
sleeve_len = wl - sleeve_short;
lip_len = style == "sliding" ? wl - sash_t - sash_play_z : lip_depth;   // sliding leaves a pocket for the sash
cr = 1.5;                                // trim corner radius
bar_mm = bar * in;
rail_mm = rail * in;
mid_mm = mid_rail * in;

// springs (only when tabs = true)
spring_gap_min = gap * in + fit_margin;                                   // sleeve face -> smallest hole
spring_need = (hole_under + hole_over) / 2 * in + fit_margin + spring_preload;  // bend range per side
spring_h = wl - 1 - spring_zgap;                                          // arm height along the wall
function spring_L(face_len, n) = min(spring_len, face_len / (2*n) - 6);
function spring_reach(L) = min(spring_need * L / (L - 2), spring_max_flex);

// ---------- casement (hinged sash) geometry, mm ----------
sz0 = 1.2;                         // sash face sits this far behind the front face
csash_t = 3.0;                     // casement sash thickness
rdep = sz0 + csash_t + 0.4;        // recess depth for the sashes
Ws1 = Wv + 2*ledge_w;              // recess size
Hs1 = Hv + 2*ledge_w;
hole_d = pin_d + hole_clear;
p_b = 2.8;  p_t = 5.3;             // bottom / top pin lengths
pen_b = 2.5;                       // bottom pin engagement once seated
D_b = 2.6;  D_t = 5.7;             // hole depths: top is deeper so the sash can be lifted in and dropped
e_b = 0.3;                         // seated sash sits this far above the recess floor
pin_in = csash_t / 2;              // pin centre inset from the sash edge = radius of the rounded hinge edge
cas_w = (Ws1 - 2*c_side - m_gap) / 2;
gap_top = pen_b + 0.3;             // free travel above the seated sash = the lift needed to install it
cas_h = Hs1 - e_b - gap_top;
zp = sz0 + csash_t / 2;            // pin axis height from the front face
ks_clear = 0.3;                    // head stop sits this far above the seated sash
ks_h = gap_top - ks_clear;         // head stop height (fills the lift gap)

assert(lip_len >= 3, "Wall too thin for sash pocket + lip: increase wall or reduce sash_t");
assert(Wv > 10 && Hv > 10, "frame_w/gap too large for this opening");
assert(flange_w * in > hole_over / 2 * in + 3, "flange_w too small to hide a hole this oversize");
assert(!is_cas || ledge_w <= ft - rdep + eps, "ledge_w must be <= cas_t - recess depth for a 45-degree ledge");
assert(!is_cas || Ws1 < Wi, "casement recess wider than the sleeve hollow");
assert(lip_len < sleeve_len, "lip longer than the sleeve");

echo(str("Sleeve ", Wo/in, " x ", Ho/in, " in (fits holes down to ", opening_w - hole_under, " x ",
         opening_h - hole_under, " in); view ", Wv/in, " x ", Hv/in, " in; trim ", Wf/in, " x ", Hf/in, " in",
         tabs ? str("; springs press in holes up to ", (Wo + 2*(spring_t + bump_h) + 2*spring_reach(spring_L(Ho, tabs_y))*(spring_L(Ho, tabs_y)-2)/spring_L(Ho, tabs_y))/in,
                    " in wide, max strain ", 100*3*spring_t*spring_reach(spring_L(Ho, tabs_y))/(2*pow(spring_L(Ho, tabs_y) - 3, 2)), " %")
              : "; springs off"));

// ---------- 2D helpers ----------
module rrect(w, h, r = cr) { offset(r = r) square([w - 2*r, h - 2*r], center = true); }

// rectangle with 45-degree chamfered corners
module crect(w, h, c) {
    polygon([[-w/2 + c, -h/2], [w/2 - c, -h/2], [w/2, -h/2 + c], [w/2, h/2 - c],
             [w/2 - c, h/2], [-w/2 + c, h/2], [-w/2, h/2 - c], [-w/2, -h/2 + c]]);
}

// grid of pane holes inside a centred region
module pane_holes(cx, cy, w, h, c, r, b) {
    pw = (w - (c - 1) * b) / c;
    ph = (h - (r - 1) * b) / r;
    for (i = [0 : c - 1], j = [0 : r - 1])
        translate([cx - w/2 + pw/2 + i * (pw + b), cy - h/2 + ph/2 + j * (ph + b)])
            square([pw, ph], center = true);
}

// the see-through area of the front layer
module view_cutouts() {
    if (is_cas) {
        square([Wv, Hv], center = true);
    } else if (style == "fixed") {
        pane_holes(0, 0, Wv, Hv, cols, rows, bar_mm);
    } else {
        // upper half: fixed panes
        uh = Hv/2 - mid_mm/2;
        pane_holes(0, mid_mm/2 + uh/2, Wv, uh, cols, rows, bar_mm);
        // lower half: open, the sliding sash shows through here
        translate([0, -(Hv/2 + mid_mm/2)/2]) square([Wv, Hv/2 - mid_mm/2], center = true);
    }
}

// ---------- labels (engraved into hidden faces) ----------
module label_text(t, size) {
    text(t, size = size, font = "DejaVu Sans:style=Bold", halign = "center", valign = "center");
}
// "A ^ TOP" on the back of the outer flange, in the top band (reads correctly when you look at the back)
module a_labels() {
    band = (Hf/2 + Ho/2) / 2;                       // middle of the top flange band
    sz = min(4.5, (Hf - Ho) / 2 - 3);
    translate([0, band, ft - label_d]) linear_extrude(label_d + 1) {
        translate([-9, 0]) label_text("A", sz);
        translate([1, 0]) polygon([[-sz*0.45, -sz*0.45], [sz*0.45, -sz*0.45], [0, sz*0.5]]);
        translate([10, 0]) label_text("TOP", sz * 0.8);
    }
}
module b_labels() {
    band = (Hf/2 + (Hi - 2*lip_fit)/2) / 2;
    sz = min(4.5, (Hf - Hi) / 2 - 3);
    translate([0, -band, it - label_d]) linear_extrude(label_d + 1) label_text("B", sz);
}

// ---------- parts ----------
// flat trim plate; the face on the print bed is the visible face, so the bevel
// grows outward as it goes up (about 38 degrees from vertical = no supports)
module trim_plate(h) {
    if (beveled_trim) {
        b = min(1.4, h * 0.6);
        hull() {
            linear_extrude(0.01) rrect(Wf - 2*b, Hf - 2*b);
            translate([0, 0, b * 1.3]) linear_extrude(h - b * 1.3) rrect(Wf, Hf);
        }
    } else linear_extrude(h) rrect(Wf, Hf);
}

// sleeve: chamfered outside corners, 45-degree lead-in at the far end, square hollow
module sleeve() {
    difference() {
        hull() {
            linear_extrude(ft + sleeve_len - sleeve_lead) crect(Wo, Ho, sleeve_chamfer);
            linear_extrude(ft + sleeve_len) crect(Wo - 2*sleeve_lead, Ho - 2*sleeve_lead, max(0.01, sleeve_chamfer - sleeve_lead*0.41));
        }
        translate([0, 0, -1]) linear_extrude(ft + sleeve_len + 2) square([Wi, Hi], center = true);
    }
}

// One spring pair ("chevron") on the +X face (only when tabs = true): two thin arms that lean outward
// from a small root block and bend sideways in the layer plane. The arms start spring_zgap above the
// flange so they are not welded to it (snap them free once after printing). The leading (far) end of
// each arm is chamfered 45 degrees so it cams inward instead of catching on the hole edge.
module chevron(L, reach) {
    z0 = ft + spring_zgap;
    translate([0, 0, ft - 0.5]) linear_extrude(spring_h + spring_zgap + 0.5)
        translate([-1, -3]) square([1 + spring_t, 6]);
    for (m = [0, 1]) mirror([0, m, 0]) {
        difference() {
            translate([0, 0, z0]) linear_extrude(spring_h)
                polygon([[0, 0], [reach, L], [reach + spring_t, L], [spring_t, 0]]);
            // 45-degree lead-in on the outer top corner
            x0 = spring_gap_min - 0.3; zt = z0 + spring_h; d = reach + spring_t + 1;
            translate([0, L + 1, 0]) rotate([90, 0, 0]) linear_extrude(L + 2)
                polygon([[x0, zt + 1], [x0 + d + 1, zt + 1], [x0 + d + 1, zt - d], [x0, zt]]);
        }
        translate([spring_t + reach * (L - 2) / L - 0.4, L - 2, z0 + spring_h / 2])
            rotate([0, 90, 0]) rotate([0, 0, 45])
                cylinder(h = bump_h + 0.4, r1 = bump_h * 1.414, r2 = 0, $fn = 4);
    }
}

module tab_set() {
    Lx = spring_L(Ho, tabs_y); Ly = spring_L(Wo, tabs_x);
    for (i = [0 : tabs_y - 1]) for (s = [-1, 1])
        translate([s * Wo/2, (i - (tabs_y - 1)/2) * Ho / tabs_y, 0])
            mirror([s < 0 ? 1 : 0, 0, 0]) chevron(Lx, spring_reach(Lx));
    for (i = [0 : tabs_x - 1]) for (s = [-1, 1])
        translate([(i - (tabs_x - 1)/2) * Wo / tabs_x, s * Ho/2, 0])
            rotate([0, 0, s * 90]) chevron(Ly, spring_reach(Ly));
}

module outer() {
    difference() {
        union() {
            if (tabs) tab_set();
            trim_plate(ft);
            sleeve();
        }
        translate([0, 0, -1]) linear_extrude(ft + 2) view_cutouts();
        if (is_cas) casement_cuts();
        if (labels) a_labels();
    }
}

// crush rib on the +X face of the lip, tapered to nothing at the lip tip for a lead-in
module lip_rib() {
    hull() {
        translate([-0.5, -0.6, it - eps]) cube([0.5 + lip_rib_h, 1.2, lip_len - 2 + eps]);
        translate([-0.5, -0.6, it + lip_len - 0.01]) cube([0.5, 1.2, 0.01]);
    }
}

module inner_trim() {
    lw = Wi - 2*lip_fit; lh = Hi - 2*lip_fit;
    difference() {
        union() {
            trim_plate(it);
            // lip plugs into the sleeve; 45-degree lead-in at its tip
            hull() {
                translate([0, 0, it - eps]) linear_extrude(lip_len - 0.8 + eps) square([lw, lh], center = true);
                translate([0, 0, it]) linear_extrude(lip_len) square([lw - 1.6, lh - 1.6], center = true);
            }
            // crush ribs: lip_ribs per long side, one fewer per short side
            nl = lip_ribs; ns = max(1, lip_ribs - 1);
            for (s = [-1, 1]) {
                for (i = [0 : nl - 1]) translate([s * lw/2, (i - (nl - 1)/2) * lh / nl, 0])
                    mirror([s < 0 ? 1 : 0, 0, 0]) lip_rib();
                for (i = [0 : ns - 1]) translate([(i - (ns - 1)/2) * lw / ns, s * lh/2, 0])
                    rotate([0, 0, s * 90]) lip_rib();
            }
        }
        translate([0, 0, -1]) linear_extrude(it + lip_len + 2) square([Wv, Hv], center = true);
        if (labels) b_labels();
    }
}

// sash geometry in ASSEMBLY coordinates (view centre = 0,0)
sash_w  = Wi - 2*sash_play_xy;
sash_h  = Hi/2 + mid_mm/2;
sash_yc = -Hi/2 + sash_h/2;              // sash centre when fully lowered

module sash2d() {
    difference() {
        translate([0, sash_yc]) square([sash_w, sash_h], center = true);
        // pane region: below the meeting rail, inside the visible rails
        px = Wv - 2*rail_mm;
        y0 = -Hv/2 + rail_mm;
        y1 = -mid_mm/2 - rail_mm;
        pane_holes(0, (y0 + y1)/2, px, y1 - y0, cols, rows, bar_mm);
    }
}

// recess for the hinged sashes, 45-degree stop ledge, and the hinge-pin holes in the top and bottom rails
module casement_cuts() {
    translate([0, 0, -1]) linear_extrude(rdep + 1) square([Ws1, Hs1], center = true);
    // chamfered stop ledge: each layer overhangs by at most one layer height, so it prints without support
    hull() {
        translate([0, 0, rdep - eps]) linear_extrude(eps) square([Ws1, Hs1], center = true);
        translate([0, 0, rdep + ledge_w]) linear_extrude(eps) square([Wv, Hv], center = true);
    }
    for (sx = [-1, 1]) {
        xp = sx * (Ws1/2 - c_side - pin_in);
        translate([xp, -Hs1/2 + 0.01, zp]) rotate([90, 0, 0]) cylinder(d = hole_d, h = D_b, $fn = 20);
        translate([xp,  Hs1/2 - 0.01, zp]) rotate([-90, 0, 0]) cylinder(d = hole_d, h = D_t, $fn = 20);
    }
}

// pin pointing +Y, printed lying flat (flat foot gives it something to stand on)
module pin_up(len) {
    translate([0, -0.5, 0]) {
        translate([0, 0, csash_t/2]) rotate([-90, 0, 0]) cylinder(d = pin_d, h = len + 0.5, $fn = 24);
        translate([-0.3, 0, 0]) cube([0.6, len + 0.5, csash_t/2]);
    }
}

// one hinged leaf in ASSEMBLY coordinates (sx = -1 left leaf, +1 right leaf), z = 0..csash_t
module leaf(sx) {
    yb = -Hs1/2 + e_b;
    x0 = sx < 0 ? -Ws1/2 + c_side : m_gap/2;
    xp = sx * (Ws1/2 - c_side - pin_in);
    intersection() {
        linear_extrude(csash_t) difference() {
            translate([x0, yb]) square([cas_w, cas_h]);
            pane_holes(x0 + cas_w/2, yb + cas_h/2, cas_w - 2*rail_mm, cas_h - 2*rail_mm, 1, cas_rows, bar_mm);
        }
        union() {
            // everything on the free-edge side of the pivot ...
            translate([sx < 0 ? xp : xp - 500, -500, -1]) cube([500, 1000, csash_t + 2]);
            // ... plus a rounded hinge edge that turns concentrically around the pin
            translate([xp, 0, csash_t/2]) rotate([90, 0, 0]) cylinder(r = csash_t/2, h = 1000, center = true, $fn = 32);
        }
    }
    translate([xp, yb + cas_h, 0]) pin_up(p_t);
    translate([xp, yb, 0]) mirror([0, 1, 0]) pin_up(p_b);
}

// both leaves side by side for printing
module casement_sash() {
    translate([-3, -(-Hs1/2 + e_b + cas_h/2), 0]) leaf(-1);
    translate([ 3, -(-Hs1/2 + e_b + cas_h/2), 0]) leaf(1);
}

// Head stop (D): a strip that presses into the recess above the seated sashes, from the front,
// so the sashes can no longer be lifted off their pins. Slots open to the back let it slide over
// the top pins. It also closes the see-through slit above the sashes. In ASSEMBLY coordinates.
module head_stop_assembled() {
    y0 = Hs1/2 - ks_h;
    difference() {
        translate([-Ws1/2 + keeper_fit, y0, 0]) cube([Ws1 - 2*keeper_fit, ks_h, rdep]);
        for (sx = [-1, 1]) {
            xp = sx * (Ws1/2 - c_side - pin_in);
            translate([xp - hole_d/2, y0 - 1, zp - hole_d/2]) cube([hole_d, ks_h + 2, rdep]);
            translate([xp, y0 - 1, zp]) rotate([-90, 0, 0]) cylinder(d = hole_d, h = ks_h + 2, $fn = 20);
        }
    }
}
// printed front face down
module head_stop() { translate([0, -(Hs1/2 - ks_h/2), 0]) head_stop_assembled(); }

module sash() {
    translate([0, -sash_yc, 0]) linear_extrude(sash_t) sash2d();
}

module preview() {
    zw = ft + wl;   // inside face of wall
    difference() {
        union() {
            color("white") outer();
            if (style == "sliding")
                color("lightskyblue")
                    translate([0, sash_raise, ft + sash_play_z/2]) linear_extrude(sash_t) sash2d();
            if (is_cas) {
                color("lightskyblue") for (sx = [-1, 1]) translate([0, 0, sz0]) leaf(sx);
                color("orange") head_stop_assembled();
            }
            color("ivory") translate([0, 0, zw + it]) mirror([0, 0, 1]) inner_trim();
            %translate([0, 0, ft]) linear_extrude(wl)
                difference() { square([Wf + 40, Hf + 40], center = true);
                               square([opening_w * in, opening_h * in], center = true); }
        }
        if (cutaway) translate([0, -500, -50]) cube([500, 1000, 200]);
    }
}

// printed stand-in for the wall: a frame with a hole of a chosen size, for fit tests
block_delta = 0;      // hole size relative to nominal, inches (total per dimension)
module hole_block() {
    linear_extrude(wl) difference() {
        rrect((opening_w + block_delta) * in + 10, (opening_h + block_delta) * in + 10, 3);
        square([(opening_w + block_delta) * in, (opening_h + block_delta) * in], center = true);
    }
}

// ---------- dispatch ----------
if (part == "outer") outer();
else if (part == "inner_trim") inner_trim();
else if (part == "sash") { if (is_cas) casement_sash(); else sash(); }
else if (part == "head_stop") head_stop();
else if (part == "hole_block") hole_block();
else if (part == "preview") preview();
