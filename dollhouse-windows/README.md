# Parametric dollhouse windows

`dollhouse_window.scad` is one OpenSCAD file that makes every piece. Change the numbers (inches) and re-export.

## Pieces
| | Piece | What it is |
|---|---|---|
| **A** | `outer` | Trim flange + sleeve through the wall + window frame. Goes on from the outside. Back says `A ^ TOP`. |
| **B** | `inner_trim` | Plain trim with a short lip and crush ribs. Pushes into A's sleeve from the inside and grips it, so A and B clamp the wall. **One B fits both fixed and casement windows.** Back says `B`. |
| **C** | `sash` | Casement: the two hinged sashes (printed as a pair). Sliding: the lower sash. |
| **D** | `head_stop` | Casement only: a strip that presses into the gap above the hinged sashes so they can't be lifted off their pins. |

Styles: `fixed` (A + B), `casement` (A + B + C + D, opens outward like the reference photo), `sliding` (A + sliding B + C).

## How it fits an imperfect hand-cut hole
- The sleeve is sized for a hole **1/8" smaller** than nominal (`hole_under`), minus 0.2 mm (`fit_margin`). It has
  chamfered corners (`sleeve_chamfer`) for rounded or out-of-square corners, and a lead-in at the far end.
- Oversize holes don't need anything: the 3/8" trim hides up to about 1/2" of oversize.
- B's crush ribs grip A's sleeve, so the two trims sandwich the wall over a range of thicknesses (about 11.7 to 15 mm; raise `lip_depth` for a thicker wall, e.g. lapped siding over the 1/2" board).
  The sleeve stops 1 mm short of the inside face (`sleeve_short`) so B always sits flat.
- Glue (E6000 or Gorilla Clear Grip, in dots) makes it permanent. Tape holds it while it dries.

The old centring springs are still there as an option (`tabs = true`), now fixed: the arms have an air gap under them
(`spring_zgap`) instead of being welded to the flange, a lead-in on their leading end, and enough reach for the
largest hole. They're off by default because the sandwich is simpler and has no thin parts to break.

## Ready-to-print files
`print_files/` has plate-ready `.3mf` files for a Bambu P1S (256 x 256 mm) and `PRINT_PLAN.md`
(what's on each plate, layer height, order, how to pre-assemble the casements). **The layer height is in each file name**:
0.20 mm for moving parts, 0.28 mm for fixed frames and trims. `TEST_PLAN.md` says what to check on the test prints.

Rebuild for another mix or hole size:

    python3 make_print_files.py --fixed 9 --casement 3 --sliding 0 --w 3 --h 5 --under 0.125

Parts avoid the P1S front-left keep-out (18 x 28 mm) and the purge line along the front (both taken from Bambu Studio's
P1S printer profile and start G-code). Individual STLs are in `stl/parts/`.

## Printing (Bambu P1S, 0.6 mm nozzle, PLA)
- Textured PEI plate: the visible face of every part is the face on the plate. Keep the plate clean.
- 3 walls, 15% infill, no supports, no brim, skirt 0 (Bambu's default). Classic or Arachne walls both work.
- Overhangs: the trim bevel is about 38 degrees, the casement stop ledge is 45 degrees, the hinge holes are 3.3 mm
  horizontal holes. Nothing needs support.
- The `.3mf` files are plain 3MF, so Bambu Studio loads geometry only. Import them, set each plate's layer height,
  and save one Bambu project (one plate per file).

## Casement hinge
Each sash has a 2.6 mm pin top and bottom on its hinge edge (`pin_d`). The frame has a **deep** hole above and a
**shallow** one below (`hole_clear` = 0.7 mm). To fit a sash: long pin up into the deep hole, lift, swing the bottom
in, drop the short pin into the shallow hole. Then press the head stop (D) into the gap above both sashes,
slots toward the window, until flush. Fitting the sashes is done **before shipping**, so the person assembling
never handles the hinge.

`./test_casement_hinge.sh` checks by computer: both sashes swing 0-100 degrees with the head stop fitted; a sash
lifts the 2.8 mm needed to install it when the stop is out; with the stop in, a 0.5 mm lift collides (sash
locked); the stop slides in over the pins. Expect every line to end in `ok`.

## Parameters you are most likely to touch
| What | Parameter | Default |
|---|---|---|
| Hole size | `opening_w`, `opening_h` | 3" x 5" |
| Wall thickness | `wall` | 0.5" |
| Smallest hole that must fit | `hole_under` | 1/8" under nominal |
| Trim overlap / thickness | `flange_w`, `flange_t` | 3/8", 1/8" |
| Sleeve into hole, clearance per side | `fit_margin` | 0.2 mm |
| B grip | `lip_rib_h` vs `lip_fit` | 0.35 / 0.25 mm |
| B lip depth (thicker walls) | `lip_depth` | 6 mm |
| Casement pins / holes | `pin_d`, `hole_clear` | 2.6 mm / +0.7 mm |
| Casement side clearance | `c_side`, `m_gap` | 0.7 / 0.8 mm |
| Head stop press fit | `keeper_fit` | 0.1 mm per end |
| Sliding sash clearance | `sash_play_xy`, `sash_play_z` | 0.4 / 0.4 mm |

## Export one window
    ./export_stl.sh win01 3 5                    # fixed
    ./export_stl.sh win03 3 5 0.5 casement       # A, B, C, D
    ./export_stl.sh win02 3.1 4.9 0.5 fixed      # a hole measured at 3.1 x 4.9

## Instruction sheet
`instructions/Dollhouse_Window_Build_Guide.pdf`: one page for fixed windows and one for casement windows, retro-Lego
style, pictures first. To rebuild after changing the model:
`instructions/render_images.sh && python3 instructions/trim_images.py && python3 instructions/build_booklet.py`
(add `sliding` to the last command for a sliding page). Needs openscad, xvfb-run, python3 with reportlab and Pillow.
