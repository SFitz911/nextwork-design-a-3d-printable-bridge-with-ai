// Visual evidence: the one-piece concept against the A1 mini's 180 mm build cube (stands in for the
// Bambu Studio plate screenshot), or the five-bay assembly preview.
view = "failure";
if (view == "failure") {
    color("orange") import("stl/concept.stl");
    color([0.2, 0.6, 1, 0.35]) translate([0, -50, 0]) cube([180, 180, 180]);
} else {
    color("orange") import("stl/preview.stl");
}
