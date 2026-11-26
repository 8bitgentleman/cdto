#!/usr/bin/env bash
# Re-render all booklet pictures (needs openscad + xvfb-run)
cd "$(dirname "$0")"; rm -rf img; mkdir -p img
r(){ xvfb-run -a openscad -D 'part="none"' -D "scene=\"$2\"" -D "style=\"$3\"" --camera=$4 --imgsize=1400,1000 --colorscheme=Tomorrow -o img/$1.png scenes.scad 2>&1 | grep -iE "error|warn" || true; }
for st in fixed casement; do
  r parts_$st       parts_$st   $st 0,0,5,48,0,15,560
  r testfit_$st     testfit     $st 0,0,20,52,0,25,640
  r glue_a_$st      step_glue_a $st 0,0,10,45,0,20,520
  r step1_$st       step1       $st 0,0,28,52,0,25,640
  r glue_b_$st      step3       $st 0,0,10,45,0,20,420
  r step4_$st       step4       $st 0,0,45,48,0,-18,640
  r tape_$st        tape        $st 0,0,10,50,0,-20,560
done
r done_out_fixed     done_out          fixed    0,0,-10,50,0,25,520
r done_out_casement  done_out_casement casement 0,0,-10,50,0,25,520
# sliding (only if any sliding windows are ordered)
r parts_sliding   parts_sliding sliding 0,0,5,48,0,15,640
r step2_sliding   step2 sliding 0,0,25,48,0,-18,620
