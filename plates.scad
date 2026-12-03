// Plate layouts for the A1 mini's 180 x 180 mm bed (stands in for Bambu Studio's Add + Arrange).
// plate = "panels2" places two copies of `stl_file` side by side; plate = "beams" places 10 crossbeams + the coupon.
plate = "panels2";
stl_file = "stl/middle_panel.stl";
gap = 10;
if (plate == "panels2") {
    for (i = [0:1]) translate([0, i * (65 + gap), 0]) import(stl_file);
} else if (plate == "beams") {
    // crossbeam STL is 10 x 80 x 10 mm; lay ten in a row, coupon (60 x 20 x 6) below them.
    for (i = [0:9]) translate([i * (10 + 6), 0, 0]) import("stl/crossbeam.stl");
    translate([0, 80 + gap, 0]) import("stl/fit_coupon.stl");
}
