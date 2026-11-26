#!/usr/bin/env bash
# Export a full set of STLs for ONE window.
#
#   ./export_stl.sh <name> <opening_w_in> <opening_h_in> [wall_in] [style] [flange_w_in]
#
# style = fixed | casement | sliding
# Examples:
#   ./export_stl.sh win01 3 5                    # nominal 3" x 5", fixed
#   ./export_stl.sh win02 3.1 4.9 0.5 fixed      # a hole measured at 3.1 x 4.9
#   ./export_stl.sh win03 3 5 0.5 casement       # hinged, like the photo
set -euo pipefail
cd "$(dirname "$0")"

name=${1:?usage: $0 <name> <w> <h> [wall] [style] [flange_w]}
w=${2:?width in inches}
h=${3:?height in inches}
wall=${4:-0.5}
style=${5:-fixed}
flange=${6:-0.375}

out="stl/$name"
mkdir -p "$out"
common=(-D "opening_w=$w" -D "opening_h=$h" -D "wall=$wall" -D "style=\"$style\"" -D "flange_w=$flange")

openscad "${common[@]}" -D 'part="outer"'      -o "$out/${name}_A_outer.stl" dollhouse_window.scad
openscad "${common[@]}" -D 'part="inner_trim"' -o "$out/${name}_B_inner_trim.stl" dollhouse_window.scad
if [ "$style" != "fixed" ]; then
  openscad "${common[@]}" -D 'part="sash"'     -o "$out/${name}_C_sash.stl" dollhouse_window.scad
fi
if [ "$style" = "casement" ]; then
  openscad "${common[@]}" -D 'part="head_stop"' -o "$out/${name}_D_head_stop.stl" dollhouse_window.scad
fi
echo "Wrote STLs to $out/"
