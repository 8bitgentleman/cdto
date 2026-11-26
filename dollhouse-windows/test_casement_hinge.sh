#!/usr/bin/env bash
# Interference test for the casement hinge. Needs openscad. Expect every line to end in "ok".
#  1. each sash swings 0..100 degrees without touching the frame (with the head stop fitted)
#  2. without the head stop, a sash can be lifted 2.8 mm (the install lift) without touching anything
#  3. with the head stop fitted, lifting a sash 0.5 mm MUST collide (the sash is locked on its pins)
#  4. the head stop slides in from the front over the top pins with the sashes seated
#  5. sanity: over-lifting 3.5 mm without the stop must collide (proves the checker sees collisions)
cd "$(dirname "$0")"
T=$(mktemp -d)
cat > $T/t.scad <<SCAD
include <$PWD/dollhouse_window.scad>
sx = -1; lift = 0; ang = 0; stop = 1; stop_dz = 0;
xp = sx * (Ws1/2 - c_side - pin_in); zc = sz0 + csash_t/2;
intersection() {
  union() { outer(); if (stop) translate([0, 0, stop_dz]) head_stop_assembled(); }
  translate([xp, lift, zc]) rotate([0, ang * (sx < 0 ? 1 : -1), 0]) translate([-xp, 0, -csash_t/2]) leaf(sx);
}
SCAD
bad=0
run() {  # args: expect(empty|hit) label -D...
  local expect=$1 label=$2; shift 2
  out=$(openscad -D 'part="none"' -D 'style="casement"' "$@" -o $T/o.stl $T/t.scad 2>&1)
  if echo "$out" | grep -q -i empty; then got=empty; else got=hit; fi
  if [ "$got" = "$expect" ]; then echo "$label: ok"; else echo "$label: FAILED (expected $expect, got $got)"; bad=1; fi
}
for sx in -1 1; do
  for a in 0 15 30 45 60 75 90 100; do run empty "sash $sx swing $a deg, stop fitted" -D "sx=$sx" -D "ang=$a"; done
  run empty "sash $sx install lift 2.8 mm, no stop" -D "sx=$sx" -D "lift=2.8" -D "stop=0"
  run hit   "sash $sx locked: lift 0.5 mm with stop collides" -D "sx=$sx" -D "lift=0.5"
  for dz in -6 -4 -2 -1; do run empty "sash $sx seated, stop sliding in at dz=$dz" -D "sx=$sx" -D "stop_dz=$dz"; done
done
run hit "checker sanity: over-lift 3.5 mm detected" -D "sx=-1" -D "lift=3.5" -D "stop=0"
exit $bad
