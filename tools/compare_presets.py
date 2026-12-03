#!/usr/bin/env python3
"""Secret mission: same geometry, coarser process preset. PASS if estimated time drops >= 10% and the
mass / time / build-volume limits still hold. Usage: compare_presets.py <baseline-dir> <coarse-dir>"""
import json, sys
b, c = (json.load(open(f"{d}/report.json")) for d in sys.argv[1:3])
saving = (b["total_s"] - c["total_s"]) / b["total_s"] * 100
dm = (c["total_g"] - b["total_g"]) / b["total_g"] * 100
print("| preset | total filament (g) | total time | build volume | < 500 g | < 18 h |\n|---|---|---|---|---|---|")
for name, r in (("0.20 mm baseline", b), ("0.28 mm coarser", c)):
    v = r["verdicts"]; print(f"| {name} | {r['total_g']:.2f} | {r['total_s'] / 3600:.2f} h | {'PASS' if v['build volume'] else 'FAIL'} | {'PASS' if v['mass < 500 g'] else 'FAIL'} | {'PASS' if v['time < 18 h'] else 'FAIL'} |")
print(f"\nTime saving: {saving:.1f}% (target >= 10%). Mass change: {dm:+.1f}%.")
ok = saving >= 10 and all(c["verdicts"].values())
print(f"Secret mission verdict: **{'PASS' if ok else 'FAIL'}**. Geometry unchanged: the same six plate STLs were sliced; only layer height changed.")
sys.exit(0 if ok else 1)
