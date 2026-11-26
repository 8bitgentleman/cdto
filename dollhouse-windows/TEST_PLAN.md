# Physical test plan

Nothing has been printed yet. Do these in order. Each step is cheap and catches a different failure.

## 0. Get real hole data (no printing)
Ask Mom for, per window: a photo with a ruler held across the **width**, and one across the **height**; the
**total wall thickness** at the hole edge; whether the siding is **flat or lapped** (overlapping boards); and
whether she can **reach the inside** of every window.

| Result | Action |
|---|---|
| All holes between 2 7/8" and about 3 1/2" wide (4 7/8" to 5 1/2" high) | Nothing to change |
| Any hole smaller than 2 7/8" x 4 7/8" | Raise `hole_under` to cover it (or print that one window with `--w/--h` set to its size) |
| Wall thinner than 11.7 mm | Raise `sleeve_short` |
| Wall thicker than 15 mm (e.g. lapped siding) | Raise `lip_depth` so B's lip still reaches A's sleeve |
| Lapped siding | Measure total thickness (above). Glue still works (E6000 fills gaps); expect small shadow gaps under the outer trim |

## 1. `TEST_1_fit_coupon` (0.28 mm, about 1 h)
A short, full-width A and B, plus two hole blocks: 1/8" under and 1/8" over nominal (width only matters here).
Best extra: cut a 3" x 1.5" hole by hand in a scrap of 1/2" particleboard or MDF. It's rougher than any printed block.

| Check | How | Pass | If it fails |
|---|---|---|---|
| Sleeve size | Calipers across the sleeve, mid-depth | 72.6 mm +/- 0.25 | Off by more: check XY compensation / flow |
| Small block | Push A in by hand | Goes in fully, flange flat | Tight: `fit_margin` +0.1, or bigger `sleeve_chamfer` |
| B into A (no glue) | Push B into A's box, flange to flange | Firm push, then B **stays put** when shaken | Too hard / ribs shave off: `lip_rib_h` -0.1. Falls out: `lip_rib_h` +0.1 |
| Visible face | Look at the plate side | Even, no first-layer marks | Clean the plate; level / Z offset |
| Labels | Back of A says `A ^ TOP`, back of B says `B` | Readable | Raise `label_d` |

## 2. `TEST_2_hinge_coupon` (0.20 mm, about 1 h)
A short casement frame with the same hinge, ledge and head stop as the real one.

| Check | How | Pass | If it fails |
|---|---|---|---|
| Ledge | Look under the 45-degree ledge | No loose strands | Lower cooling-fan overhang threshold or print slower |
| Install | Long pin up into the deep hole, lift, swing in, drop | No tools, under 30 s | Pins tight: `hole_clear` +0.1 |
| Swing | Swing each sash 0 to 100 degrees | Free, no rubbing, closes against the ledge | Rubs on the side: `c_side` +0.2 |
| Head stop | Press the strip into the gap above the sashes | Snug, flush; sashes still swing | Loose: `keeper_fit` -0.05. Won't go in: +0.05 |
| Locked | Turn upside down and shake | Sashes stay on | Head stop not fully home |
| Pry | Open to the stop, press the free edge with ~500 g (kitchen scale) | Nothing cracks | Accept for display use; avoid for play |
| Wobble | Wiggle a closed sash | Barely moves | Sloppy: `hole_clear` -0.1 |

## 3. Glue test
Glue a piece of scrap PLA to painted chipboard (and lapped siding, if that's what's on the house) with the same
glue. After 24 h, pull it by hand. **Pass:** the board tears before the joint lets go.

## 4. `TEST_3` and `TEST_4`: one real window of each style
Check the flange is flat (straightedge, under 0.3 mm gap), B grips, and the casement works at full height.
These are real windows. Send Mom a photo of each before printing the rest.
