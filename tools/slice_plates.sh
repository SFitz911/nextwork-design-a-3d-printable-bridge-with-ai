#!/usr/bin/env bash
# Build the six plates of the full kit (2 start + 6 middle + 2 end panels, 10 crossbeams, 1 fit coupon) with
# plates.scad, check each plate fits the bed, slice each with PrusaSlicer's CLI and write the constraint report.
# Usage: slice_plates.sh <profile.ini> <outdir> [extra prusa-slicer args, e.g. --layer-height 0.28]
set -euo pipefail
cd "$(dirname "$0")/.."
PROFILE=$1; OUT=$2; shift 2; mkdir -p "$OUT" plates
mk() { [ -s plates/$1.stl ] || openscad -q -D "plate=\"$2\"" -D "stl_file=\"$3\"" -o plates/$1.stl plates.scad; }
mk plate1 panels2 stl/start_panel.stl
mk plate2 panels2 stl/middle_panel.stl
mk plate3 panels2 stl/middle_panel.stl
mk plate4 panels2 stl/middle_panel.stl
mk plate5 panels2 stl/end_panel.stl
mk plate6 beams   ""
python3 tools/fit_check.py plates/plate?.stl > "$OUT/plate-fit.txt" || { cat "$OUT/plate-fit.txt"; exit 1; }
for n in 1 2 3 4 5 6; do
  prusa-slicer --export-gcode --load "$PROFILE" "$@" --center 90,90 -o "$OUT/plate$n.gcode" plates/plate$n.stl > "$OUT/plate$n.log" 2>&1 \
    || { echo "plate $n: slicer error"; tail -5 "$OUT/plate$n.log"; exit 1; }
done
cat "$OUT/plate-fit.txt"; echo
python3 tools/report.py "$OUT"
