# Handoff: parametric 3D-printed dollhouse windows

## The job
12 windows for a hand-built dollhouse; holes nominally 3" x 5", hand cut in 1/2" (true) chipboard, can't be
measured from here. White PLA, Bambu P1S, 0.6 mm nozzle. 3 casement (hinged, like the reference photo), 9 fixed.
A separate trim piece goes on the inside of the wall. Assembled by a non-technical person from a picture sheet.

## What's here
| File | What |
|---|---|
| `dollhouse_window.scad` | The whole design; parameters at the top, in inches unless marked mm |
| `make_print_files.py` | Exports STLs, packs P1S plates (`print_files/*.3mf`), writes `PRINT_PLAN.md` |
| `TEST_PLAN.md` | What to check on the test prints, pass/fail, which parameter to change |
| `test_casement_hinge.sh` | Computer interference test of the hinge and head stop |
| `instructions/` | Picture-only build sheet (one page per style) and the scripts that render it |
| `export_stl.sh` | One window's STLs for a custom hole size |
| `dollhouse_windows_print_kit.zip` | Everything needed to print, in one file |

## Changes after the engineering review (all verified in OpenSCAD)
| Review finding | Change |
|---|---|
| Spring arms were welded to the flange along their whole bottom edge, so they could only bend across layer lines (~6-9% strain); flat leading ends caught the hole edge; reach was 0.24 mm short of the largest hole | Springs **off by default** (`tabs = false`). A and B now clamp the wall like a sandwich: B's lip has crush ribs (`lip_ribs`, `lip_rib_h`) that grip A's sleeve. If springs are turned back on, arms float on a `spring_zgap` air gap, have a 45-degree lead-in, and reach includes `fit_margin` + `spring_preload` |
| Undersize was the hard limit | `hole_under` 1/16" -> **1/8"**; sleeve corners chamfered (`sleeve_chamfer`), lead-in at the far end (`sleeve_lead`). The sleeve is still 2.8 mm *bigger* than before because the spring allowance went away, so the glass area grew by ~0.17" each way |
| Sleeve stopped only 0.2 mm short of the inside face | `sleeve_short = 1.0` |
| Casement stop ledge was a 1.6 mm square overhang that would droop into the 0.4 mm sash clearance | **45-degree chamfered ledge**, `ledge_w = 1.4` |
| Casement sashes were held by gravity only; 1.2 mm see-through slit above them | New part **D, head stop**: presses into the gap above the sashes, slots over the pins. A 0.5 mm lift now collides (tested). Fitted by Matt before shipping |
| Casement A could be installed upside down | `A ^ TOP` engraved on the back of every A, `B` on every B (`labels`, `label_d`) |
| B fit (0.2 mm) likely tight; nothing held B while gluing | `lip_fit = 0.25`, ribs give the grip; one B for fixed + casement (`lip_depth = 6`) |
| Hinge numbers buried in derived code; README out of date | `pin_d`, `hole_clear`, `ledge_w`, `c_side`, `m_gap`, `keeper_fit` are Customizer parameters; README rewritten |
| Sheet: colours vs white parts, test-fit as a footnote, two step 3s, no glue named, glue line at the edge, "ask Matt" dead end | Two pages (fixed / casement). Step 1 is the no-glue test fit; glue **dots** a finger-width in; glue named (E6000 / Gorilla Clear Grip); tape while drying; "all pieces are white"; "photo the hole with a ruler and send it to Matt"; this-way-up tip. Casement A ships with sashes on, so there's no hinge step |
| Plate plan | Layer height per plate (0.20 moving parts, 0.28 fixed/trims), in the file name. Keep-out (18 x 28) and purge-line stub (X 239.5-240, Y 1-11) are obstacles, checked against Bambu's P1S profile. Test plates are short coupons first, then one real window of each style that counts toward the 12. **11 plates** (was 13); sash plate merged into the casement plate |
| Filament estimate assumed solid parts | Estimate x 0.8 for infill: about 0.79 kg for all 11 plates (the old plan said 1.04 kg solid for the mass plates alone) |

## Verified in software
- All parts build in OpenSCAD 2021.01 and are watertight.
- `test_casement_hinge.sh`: 29/29 ok (swing 0-100 degrees with stop fitted, install lift without stop, locked with stop, stop slides in, checker sanity).
- Sleeve clears a hole 1/8" under nominal; with B in place, only the 10 crush ribs touch A.
- Head stop doesn't overlap the frame. Optional springs no longer touch the flange.
- All 11 plates: parts on the bed, no overlaps, clear of the keep-out and purge line.

## Still open (needs a real print or real data)
1. Nothing printed yet. Follow `TEST_PLAN.md`; coupons first.
2. Real hole sizes, wall thickness and siding type are unknown; ask Mom (step 0 of the test plan).
3. Crush-rib grip, head-stop press fit and glue are tuning guesses until printed.
4. Casement pins (2.6 mm) are fine for adults; a child prying a sash past its stop can snap one.
5. Casement trim stands 6.0 mm off the wall vs 3.2 mm for fixed windows (needed around the hinge holes). Confirm
   Mom is fine with that, or set `flange_t = 0.236` for the fixed ones to match (about +20 g of PLA per fixed window).
6. Bambu Studio wasn't available; plates are plain 3MF and print times are unverified.

## Rebuild
```
python3 make_print_files.py --fixed 9 --casement 3 --sliding 0 --w 3 --h 5    # STLs + plates + plan
./test_casement_hinge.sh
instructions/render_images.sh && python3 instructions/trim_images.py && python3 instructions/build_booklet.py
```
Needs openscad, python3 with reportlab and Pillow, and xvfb-run for the pictures.
