#!/usr/bin/env python3
"""Constraint report from sliced plates: per-plate filament mass + estimated time, totals, and PASS/FAIL
against the brief (every part inside 180^3, < 500 g, < 18 h). Usage: report.py <slice-dir> [--json out.json]"""
import sys, re, glob, json, os
d = sys.argv[1]
def secs(s):
    t = 0
    for v, u in re.findall(r"(\d+)([dhms])", s): t += int(v) * {"d": 86400, "h": 3600, "m": 60, "s": 1}[u]
    return t
rows, inside = [], True
for g in sorted(glob.glob(f"{d}/plate*.gcode"), key=lambda p: int(re.search(r"plate(\d+)", p).group(1))):
    txt = open(g).read()
    grams = float(re.search(r"; (?:total )?filament used \[g\] = ([\d.]+)", txt).group(1))
    est = re.search(r"; estimated printing time \(normal mode\) = (.+)", txt).group(1).strip()
    xs, ys, zs = [], [], []
    for m in re.finditer(r"^G1 (?=[^;\n]*E[\d.])[^;\n]*", txt, re.M):   # extruding moves only
        line = m.group(0)
        for ax, arr in (("X", xs), ("Y", ys), ("Z", zs)):
            v = re.search(ax + r"(-?[\d.]+)", line)
            if v: arr.append(float(v.group(1)))
    zmax = max(float(z) for z in re.findall(r"^G1 Z([\d.]+)", txt, re.M))
    ok = min(xs) >= 0 and min(ys) >= 0 and max(xs) <= 180 and max(ys) <= 180 and zmax <= 180
    inside &= ok
    rows.append(dict(plate=int(re.search(r"plate(\d+)", g).group(1)), grams=grams, time=est, seconds=secs(est),
                     extents=f"X {min(xs):.1f}-{max(xs):.1f}, Y {min(ys):.1f}-{max(ys):.1f}, Zmax {zmax:.2f}", inside=ok))
tg = sum(r["grams"] for r in rows); ts = sum(r["seconds"] for r in rows)
print("| plate | filament (g) | estimated time | extrusion extents (mm) | inside 180^3 |\n|---|---|---|---|---|")
for r in rows: print(f"| {r['plate']} | {r['grams']:.2f} | {r['time']} | {r['extents']} | {'yes' if r['inside'] else 'NO'} |")
print(f"| **total** | **{tg:.2f}** | **{ts // 3600}h {ts % 3600 // 60}m ({ts / 3600:.2f} h)** | | |\n")
v = {"build volume": inside, "mass < 500 g": tg < 500, "time < 18 h": ts < 18 * 3600}
for k, ok in v.items(): print(f"- {k}: **{'PASS' if ok else 'FAIL'}**")
print("- 100-pound centered load: **UNVERIFIED target** (slicing proves manufacturability only; physical, supervised load testing is required before any capacity claim).")
json.dump(dict(rows=rows, total_g=tg, total_s=ts, verdicts=v), open(os.path.join(d, "report.json"), "w"), indent=1)
