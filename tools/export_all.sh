#!/usr/bin/env bash
# OpenSCAD 2021.01 CLI exports (the guide uses the OpenSCAD GUI: Render, then Export as STL).
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p stl
openscad -q -o stl/concept.stl concept.scad
for p in start_panel middle_panel end_panel crossbeam coupon; do
  out=$p; [ $p = coupon ] && out=fit_coupon
  openscad -q -D "part=\"$p\"" -o stl/$out.stl bridge.scad
done
openscad -q -D 'part="preview"' -o stl/preview.stl bridge.scad
ls -1 stl
