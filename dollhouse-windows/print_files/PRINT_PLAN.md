# Print plan

Hole 3.0 x 5.0 in, wall 0.5 in, parts fit holes from 0.125 in under to 0.125 in over nominal. Windows: 9 fixed, 3 casement, 0 sliding.
The full-size TEST windows are real windows: the MASS plates make the rest.

## Bambu Studio settings
- Printer **P1S, 0.6 mm nozzle**, filament **Generic PLA** (white), plate **Textured PEI** (the visible face is on the plate).
- **Layer height: the one in the file name.** 0.20 mm for anything that moves (casement, sliding); 0.28 mm for fixed frames and inner trims (about 30% faster).
- 3 walls, 15% infill, **no supports**, no brim. Skirt is 0 by default; leave it.
- These .3mf files are plain 3MF, so Bambu Studio loads geometry only. Import each one, set the layer height, and save them all into **one Bambu project** (one plate per file) so each later print is just *Print plate*.
- Parts already avoid the front-left keep-out (18 x 28 mm) and the purge line. If Bambu re-centres them, press `A` (Arrange).

## Plates

| # | File | Layer | Contents | PLA (est.) |
|---|---|---|---|---|
| 1 | `TEST_1_fit_coupon_0.28mm.3mf` | 0.28 mm | 1x coupon_fixed_outer, 1x coupon_inner_trim, 1x coupon_hole_small, 1x coupon_hole_large | 61 g |
| 2 | `TEST_2_hinge_coupon_0.20mm.3mf` | 0.20 mm | 1x coupon_cas_outer, 1x coupon_cas_sashes, 1x coupon_head_stop | 32 g |
| 3 | `TEST_3_fixed_window_0.28mm.3mf` | 0.28 mm | 1x fixed_outer, 1x inner_trim | 53 g |
| 4 | `TEST_4_casement_window_0.20mm.3mf` | 0.20 mm | 1x casement_outer, 1x inner_trim, 1x casement_sashes, 1x head_stop | 74 g |
| 5 | `MASS_01_2xcasement_outer_2xcasement_sashes_2xhead_stop_0.20mm.3mf` | 0.20 mm | 2x casement_outer, 2x casement_sashes, 2x head_stop | 102 g |
| 6 | `MASS_02_3xfixed_outer_0.28mm.3mf` | 0.28 mm | 3x fixed_outer | 92 g |
| 7 | `MASS_03_3xfixed_outer_0.28mm.3mf` | 0.28 mm | 3x fixed_outer | 92 g |
| 8 | `MASS_04_2xfixed_outer_1xinner_trim_0.28mm.3mf` | 0.28 mm | 2x fixed_outer, 1x inner_trim | 84 g |
| 9 | `MASS_05_3xinner_trim_0.28mm.3mf` | 0.28 mm | 3x inner_trim | 68 g |
| 10 | `MASS_06_3xinner_trim_0.28mm.3mf` | 0.28 mm | 3x inner_trim | 68 g |
| 11 | `MASS_07_3xinner_trim_0.28mm.3mf` | 0.28 mm | 3x inner_trim | 68 g |

**11 plates, about 0.79 kg of PLA** (solid volume x 0.8; the thin flanges are partly 15% infill).

## Order
1. `TEST_1_fit_coupon` and `TEST_2_hinge_coupon` (short versions, about an hour each). Run the checks in `TEST_PLAN.md`. Change numbers in `dollhouse_window.scad` and rerun this script if anything fails.
2. `TEST_3` / `TEST_4`: one full window of each style. Check flatness and looks; these are kept.
3. The `MASS_` plates.

## Sorting and pre-assembly (Matt, before shipping)
- Every inner trim (B) is the same for fixed and casement windows.
- **Casement windows: fit the sashes yourself.** Hold A face up (the side without the box). Put a sash's long pin into the deep top hole, lift, swing the bottom in, drop the short pin into the bottom hole. Check it swings. Then press the head-stop strip into the gap above both sashes, slots toward the window, flat face out, until flush. A dot of glue at each end makes it permanent. Tape the sashes shut for shipping.
- If the optional springs are on (`tabs = true`), run a knife under each spring arm once to free it from the flange.
