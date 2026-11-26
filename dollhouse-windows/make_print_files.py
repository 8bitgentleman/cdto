#!/usr/bin/env python3
"""Build ready-to-print Bambu Studio plates (.3mf) from dollhouse_window.scad.

  python3 make_print_files.py                       # 9 fixed + 3 casement (default)
  python3 make_print_files.py --fixed 6 --casement 3 --sliding 3
  python3 make_print_files.py --w 3.1 --h 4.9       # different hole size

Needs openscad. Output goes to print_files/ (plates + PRINT_PLAN.md) and stl/parts/.
Each .3mf is standard 3MF (geometry only): parts are pre-arranged inside a 256 x 256 mm plate (P1S bed),
visible face down, no supports. Bambu Studio loads these as geometry only, so pick the 0.6 mm nozzle /
PLA profile and the layer height in the file name (0.20 or 0.28 mm) for each plate.
"""
import argparse, math, os, re, subprocess, zipfile
from collections import OrderedDict

HERE = os.path.dirname(os.path.abspath(__file__))
SCAD = os.path.join(HERE, "dollhouse_window.scad")
BED, GAP = 256.0, 3.0                  # P1S plate, spacing between parts
# plate edges, plus the purge ("nozzle load") line the P1S start G-code draws along the front at Y 1-1.5
MARGIN_L, MARGIN_R, MARGIN_FRONT, MARGIN_REAR = 3.0, 3.0, 4.0, 3.0
# areas nothing may touch (x, y, w, h), from Bambu Studio's P1S printer profile and start G-code:
#   bed_exclude_area 0x0..18x28 (front-left), and the purge line's return stub at X 239.5-240, Y 1-11
OBSTACLES = [(0.0, 0.0, 20.0, 30.0), (236.0, 0.0, 20.0, 14.0)]
PLA_DENSITY = 1.24
INFILL_FACTOR = 0.8          # sliced mass / solid mass: thin flanges are partly 15% infill (rough)


# ------------------------------------------------------------------ STL export / load
def export_stl(path, defs):
    if os.path.exists(path) and os.path.getmtime(path) > os.path.getmtime(SCAD) and not ARGS.force:
        return
    cmd = ["openscad", "-o", path, SCAD]
    for k, v in defs.items():
        cmd += ["-D", f"{k}={v}"]
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode != 0:
        raise SystemExit(f"openscad failed for {path}:\n{r.stderr}")


def load_stl(path):
    """ASCII STL -> (vertices, triangles) with shared vertices."""
    idx, verts, tris, cur = {}, [], [], []
    for line in open(path):
        m = re.match(r"\s*vertex\s+(\S+)\s+(\S+)\s+(\S+)", line)
        if not m:
            continue
        p = tuple(round(float(g), 4) for g in m.groups())
        if p not in idx:
            idx[p] = len(verts)
            verts.append(p)
        cur.append(idx[p])
        if len(cur) == 3:
            if len(set(cur)) == 3:
                tris.append(tuple(cur))
            cur = []
    return verts, tris


class Part:
    def __init__(self, name, path):
        self.name = name
        self.v, self.t = load_stl(path)
        xs, ys, zs = zip(*self.v)
        self.min = (min(xs), min(ys), min(zs))
        self.w, self.h, self.d = max(xs) - min(xs), max(ys) - min(ys), max(zs) - min(zs)
        vol = 0.0
        for a, b, c in self.t:
            A, B, C = self.v[a], self.v[b], self.v[c]
            vol += (A[0]*(B[1]*C[2]-B[2]*C[1]) - A[1]*(B[0]*C[2]-B[2]*C[0]) + A[2]*(B[0]*C[1]-B[1]*C[0])) / 6
        self.cm3 = abs(vol) / 1000


# ------------------------------------------------------------------ packing (MaxRects, 90-degree turns allowed)
class Plate:
    def __init__(self):
        self.free = [(MARGIN_L, MARGIN_FRONT, BED - MARGIN_L - MARGIN_R, BED - MARGIN_FRONT - MARGIN_REAR)]
        self.items = []          # (part, x, y, rotated)
        for ox, oy, ow, oh in OBSTACLES:
            self._split(ox, oy, ow + GAP, oh + GAP)

    def try_add(self, part, commit=True):
        best = None
        for rot in (False, True):
            w, h = (part.h, part.w) if rot else (part.w, part.h)
            w, h = w + GAP, h + GAP
            for fx, fy, fw, fh in self.free:
                if w <= fw + GAP and h <= fh + GAP:     # GAP is only needed between parts, not at the edge
                    score = min(fw - w, fh - h)
                    if best is None or score < best[0]:
                        best = (score, fx, fy, rot, w, h)
        if not best:
            return False
        _, bx, by, _, bw, bh = best
        if any(bx < ox + ow and bx + bw - GAP > ox and by < oy + oh and by + bh - GAP > oy for ox, oy, ow, oh in OBSTACLES):
            raise SystemExit("packer placed a part in a keep-out area")
        if commit:
            _, x, y, rot, w, h = best
            self.items.append((part, x, y, rot))
            self._split(x, y, w, h)
        return True

    def _split(self, x, y, w, h):
        new = []
        for fx, fy, fw, fh in self.free:
            if x >= fx + fw or x + w <= fx or y >= fy + fh or y + h <= fy:
                new.append((fx, fy, fw, fh)); continue
            if x > fx:                 new.append((fx, fy, x - fx, fh))
            if x + w < fx + fw:        new.append((x + w, fy, fx + fw - (x + w), fh))
            if y > fy:                 new.append((fx, fy, fw, y - fy))
            if y + h < fy + fh:        new.append((fx, y + h, fw, fy + fh - (y + h)))
        # drop rectangles contained in another
        self.free = [r for i, r in enumerate(new)
                     if not any(j != i and o[0] <= r[0] and o[1] <= r[1] and o[0]+o[2] >= r[0]+r[2] and o[1]+o[3] >= r[1]+r[3]
                                for j, o in enumerate(new))]


# ------------------------------------------------------------------ 3MF writer
def write_3mf(path, title, plate):
    objs, n = [], 0
    for i, (part, x, y, rot) in enumerate(plate.items, 1):
        out = []
        for vx, vy, vz in part.v:
            px, py, pz = vx - part.min[0], vy - part.min[1], vz - part.min[2]
            if rot:                                    # 90 degrees about Z, then re-zero
                px, py = part.h - py, px
            out.append((px + x, py + y, pz))
        verts = "".join(f'<vertex x="{a:.4f}" y="{b:.4f}" z="{c:.4f}"/>' for a, b, c in out)
        tris = "".join(f'<triangle v1="{a}" v2="{b}" v3="{c}"/>' for a, b, c in part.t)
        objs.append(f'<object id="{i}" type="model" name="{part.name}"><mesh><vertices>{verts}</vertices>'
                    f'<triangles>{tris}</triangles></mesh></object>')
    items = "".join(f'<item objectid="{i}"/>' for i in range(1, len(plate.items) + 1))
    model = ('<?xml version="1.0" encoding="UTF-8"?>\n'
             '<model unit="millimeter" xml:lang="en-US" xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02">'
             f'<metadata name="Title">{title}</metadata><resources>{"".join(objs)}</resources><build>{items}</build></model>')
    ct = ('<?xml version="1.0" encoding="UTF-8"?>\n<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
          '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
          '<Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/></Types>')
    rels = ('<?xml version="1.0" encoding="UTF-8"?>\n<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
            '<Relationship Target="/3D/3dmodel.model" Id="rel0" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/></Relationships>')
    with zipfile.ZipFile(path, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("[Content_Types].xml", ct)
        z.writestr("_rels/.rels", rels)
        z.writestr("3D/3dmodel.model", model)


# ------------------------------------------------------------------ main
def main():
    stl_dir = os.path.join(HERE, "stl", "parts")
    out_dir = os.path.join(HERE, "print_files")
    os.makedirs(stl_dir, exist_ok=True)
    os.makedirs(out_dir, exist_ok=True)
    for d in (out_dir, stl_dir):
        for f in os.listdir(d):
            if f.endswith((".3mf", ".stl")):
                os.remove(os.path.join(d, f))

    base = {"opening_w": ARGS.w, "opening_h": ARGS.h, "wall": ARGS.wall}
    short_fix = dict(base, opening_h=1.5)                  # fit coupon: full width, short
    short_cas = dict(base, opening_h=2.0, cas_rows=1)      # hinge coupon: same hinge, short sashes
    defs = OrderedDict([
        # production parts
        ("fixed_outer",     dict(base, part='"outer"', style='"fixed"')),
        ("inner_trim",      dict(base, part='"inner_trim"', style='"fixed"')),     # shared by fixed + casement
        ("casement_outer",  dict(base, part='"outer"', style='"casement"')),
        ("casement_sashes", dict(base, part='"sash"', style='"casement"')),
        ("head_stop",       dict(base, part='"head_stop"', style='"casement"')),
        ("sliding_outer",   dict(base, part='"outer"', style='"sliding"')),
        ("sliding_inner",   dict(base, part='"inner_trim"', style='"sliding"')),
        ("sliding_sash",    dict(base, part='"sash"', style='"sliding"')),
        # test coupons
        ("coupon_fixed_outer", dict(short_fix, part='"outer"', style='"fixed"')),
        ("coupon_inner_trim",  dict(short_fix, part='"inner_trim"', style='"fixed"')),
        ("coupon_hole_small",  dict(short_fix, part='"hole_block"', block_delta=-ARGS.under)),
        ("coupon_hole_large",  dict(short_fix, part='"hole_block"', block_delta=ARGS.over)),
        ("coupon_cas_outer",   dict(short_cas, part='"outer"', style='"casement"')),
        ("coupon_cas_sashes",  dict(short_cas, part='"sash"', style='"casement"')),
        ("coupon_head_stop",   dict(short_cas, part='"head_stop"', style='"casement"')),
    ])
    for d in defs.values():
        d["hole_under"] = ARGS.under
        d["hole_over"] = ARGS.over
    P = {}
    for name, d in defs.items():
        if name.startswith("sliding") and not ARGS.sliding:
            continue
        path = os.path.join(stl_dir, f"{name}.stl")
        export_stl(path, d)
        P[name] = Part(name, path)
        print(f"  {name:19s} {P[name].w:6.1f} x {P[name].h:6.1f} x {P[name].d:5.1f} mm  {P[name].cm3:5.1f} cm3")

    plates = []                       # (filename, title, Plate, kind, layer)

    def plate_of(name, parts, kind, layer):
        pl = Plate()
        for p in parts:
            if not pl.try_add(P[p]):
                raise SystemExit(f"{name}: {p} does not fit")
        plates.append((name, name.replace("_", " "), pl, kind, layer))

    # ---- test plates: two quick coupons first, then one full window of each style in use
    plate_of("TEST_1_fit_coupon", ["coupon_fixed_outer", "coupon_inner_trim", "coupon_hole_small", "coupon_hole_large"], "test", "0.28")
    if ARGS.casement:
        plate_of("TEST_2_hinge_coupon", ["coupon_cas_outer", "coupon_cas_sashes", "coupon_head_stop"], "test", "0.20")
    if ARGS.fixed:
        plate_of("TEST_3_fixed_window", ["fixed_outer", "inner_trim"], "test", "0.28")
    if ARGS.casement:
        plate_of("TEST_4_casement_window", ["casement_outer", "inner_trim", "casement_sashes", "head_stop"], "test", "0.20")
    if ARGS.sliding:
        plate_of("TEST_5_sliding_window", ["sliding_outer", "sliding_inner", "sliding_sash"], "test", "0.20")

    # ---- mass plates: casement and sliding parts need 0.20 mm layers (moving fits); fixed parts and
    # the plain inner trims print at 0.28 mm. Parts only share a plate with parts of the same layer height.
    # (the test windows are real windows too, so the mass plates make one fewer of each style)
    nf, nc, ns = max(0, ARGS.fixed - 1), max(0, ARGS.casement - 1), max(0, ARGS.sliding - 1)
    classes = [("0.20", [("casement_outer", nc), ("casement_sashes", nc), ("head_stop", nc),
                         ("sliding_outer", ns), ("sliding_inner", ns), ("sliding_sash", ns)]),
               ("0.28", [("fixed_outer", nf), ("inner_trim", nf + nc)])]
    n = 0
    for layer, groups in classes:
        mass = []
        for name, count in sorted(groups, key=lambda g: -P[g[0]].w * P[g[0]].h if g[1] else 0):
            for _ in range(count):
                if not any(pl.try_add(P[name]) for pl in reversed(mass)):
                    pl = Plate(); pl.try_add(P[name]); mass.append(pl)
        for pl in mass:
            n += 1
            counts = OrderedDict()
            for part, *_ in pl.items:
                counts[part.name] = counts.get(part.name, 0) + 1
            desc = "_".join(f"{c}x{k}" for k, c in counts.items())
            plates.append((f"MASS_{n:02d}_{desc}", f"mass plate {n}", pl, "mass", layer))

    # ---- write + report
    plan = ["# Print plan", "",
            f"Hole {ARGS.w} x {ARGS.h} in, wall {ARGS.wall} in, parts fit holes from {ARGS.under} in under to "
            f"{ARGS.over} in over nominal. Windows: {ARGS.fixed} fixed, {ARGS.casement} casement, {ARGS.sliding} sliding.",
            "The full-size TEST windows are real windows: the MASS plates make the rest.", "",
            "## Bambu Studio settings",
            "- Printer **P1S, 0.6 mm nozzle**, filament **Generic PLA** (white), plate **Textured PEI** (the visible face is on the plate).",
            "- **Layer height: the one in the file name.** 0.20 mm for anything that moves (casement, sliding); "
            "0.28 mm for fixed frames and inner trims (about 30% faster).",
            "- 3 walls, 15% infill, **no supports**, no brim. Skirt is 0 by default; leave it.",
            "- These .3mf files are plain 3MF, so Bambu Studio loads geometry only. Import each one, set the layer height, "
            "and save them all into **one Bambu project** (one plate per file) so each later print is just *Print plate*.",
            "- Parts already avoid the front-left keep-out (18 x 28 mm) and the purge line. If Bambu re-centres them, press `A` (Arrange).",
            "", "## Plates", "", "| # | File | Layer | Contents | PLA (est.) |", "|---|---|---|---|---|"]
    total_g = 0.0
    for i, (name, title, pl, kind, layer) in enumerate(plates, 1):
        fname = f"{name}_{layer}mm.3mf"
        write_3mf(os.path.join(out_dir, fname), title, pl)
        counts = OrderedDict()
        g = 0.0
        for part, *_ in pl.items:
            counts[part.name] = counts.get(part.name, 0) + 1
            g += part.cm3 * PLA_DENSITY * INFILL_FACTOR
        total_g += g
        cont = ", ".join(f"{c}x {k}" for k, c in counts.items())
        plan.append(f"| {i} | `{fname}` | {layer} mm | {cont} | {g:.0f} g |")
        print(f"  plate {fname}: {cont} ({g:.0f} g)")
    plan += ["", f"**{len(plates)} plates, about {total_g/1000:.2f} kg of PLA** "
             f"(solid volume x {INFILL_FACTOR}; the thin flanges are partly 15% infill).",
             "",
             "## Order",
             "1. `TEST_1_fit_coupon` and `TEST_2_hinge_coupon` (short versions, about an hour each). Run the checks in "
             "`TEST_PLAN.md`. Change numbers in `dollhouse_window.scad` and rerun this script if anything fails.",
             "2. `TEST_3` / `TEST_4`: one full window of each style. Check flatness and looks; these are kept.",
             "3. The `MASS_` plates.",
             "",
             "## Sorting and pre-assembly (Matt, before shipping)",
             "- Every inner trim (B) is the same for fixed and casement windows.",
             "- **Casement windows: fit the sashes yourself.** Hold A face up (the side without the box). Put a sash's long pin "
             "into the deep top hole, lift, swing the bottom in, drop the short pin into the bottom hole. Check it swings. "
             "Then press the head-stop strip into the gap above both sashes, slots toward the window, flat face out, until flush. "
             "A dot of glue at each end makes it permanent. Tape the sashes shut for shipping.",
             "- If the optional springs are on (`tabs = true`), run a knife under each spring arm once to free it from the flange."]
    open(os.path.join(out_dir, "PRINT_PLAN.md"), "w").write("\n".join(plan) + "\n")
    print(f"\n{len(plates)} plates written to {out_dir}")


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--w", type=float, default=3.0, help="opening width, inches")
    ap.add_argument("--h", type=float, default=5.0, help="opening height, inches")
    ap.add_argument("--wall", type=float, default=0.5, help="wall thickness, inches")
    ap.add_argument("--under", type=float, default=0.125, help="holes may be this much under nominal, inches total")
    ap.add_argument("--over", type=float, default=0.125, help="holes may be this much over nominal, inches total (test blocks)")
    ap.add_argument("--fixed", type=int, default=9)
    ap.add_argument("--casement", type=int, default=3)
    ap.add_argument("--sliding", type=int, default=0)
    ap.add_argument("--force", action="store_true", help="re-export every STL")
    ARGS = ap.parse_args()
    main()
