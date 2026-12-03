#!/usr/bin/env python3
"""Bounding box + solid volume of each STL, checked against the A1 mini's 180 x 180 x 180 mm build volume.
Stands in for dropping each model on Bambu Studio's virtual plate. Usage: fit_check.py stl/*.stl"""
import sys, struct, re
def tris(path):
    data = open(path, "rb").read()
    if data[:5] == b"solid" and b"facet" in data[:400]:
        v = [tuple(map(float, m)) for m in re.findall(rb"vertex\s+(\S+)\s+(\S+)\s+(\S+)", data)]
        return [v[i:i + 3] for i in range(0, len(v), 3)]
    n = struct.unpack("<I", data[80:84])[0]
    return [[struct.unpack("<3f", data[84 + 50 * i + 12 + 12 * k:84 + 50 * i + 24 + 12 * k]) for k in range(3)] for i in range(n)]
LIMIT = 180.0
ok_all = True
print(f"{'part':16} {'X mm':>8} {'Y mm':>8} {'Z mm':>8} {'volume cm3':>11}  fits 180^3 as exported")
for p in sys.argv[1:]:
    t = tris(p); pts = [q for tri in t for q in tri]
    dims = [max(q[i] for q in pts) - min(q[i] for q in pts) for i in range(3)]
    vol = sum((a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0]) + a[2] * (b[0] * c[1] - b[1] * c[0])) for a, b, c in t) / 6 / 1000
    fits = all(d <= LIMIT for d in dims)
    name = p.split("/")[-1][:-4]
    if name not in ("concept", "preview"): ok_all &= fits
    print(f"{name:16} {dims[0]:8.1f} {dims[1]:8.1f} {dims[2]:8.1f} {abs(vol):11.2f}  {'PASS' if fits else 'FAIL'}")
print("printable parts all fit:", "PASS" if ok_all else "FAIL")
sys.exit(0 if ok_all else 1)
