// Five-bay modular version of my Pratt-style truss bridge for a 180 mm bed. Written for this repo.
// Each side = 5 flat-printed panels joined end to end with dovetail tabs. 10 identical beams tie the sides:
// 5 at floor level and 5 (flipped) at the top, each locked by a half-lap joint into a notch on the chord's outer edge.
// part = preview | start_panel | middle_panel | end_panel | crossbeam | coupon
part = "preview";

L = 609.6;  W = 80;  H = 65;  T = 8;
BAR = 10;   WEB = 8; BAYS = 5;
bay = L / BAYS;                          // 121.92 mm per panel
GAP = 0.3;                               // clearance on every mating feature
DT_LEN = 8; DT_ROOT = 4; DT_TIP = 6;     // dovetail length, root width, tip width
BEAM = 10;

// ---------- panel, as a 2D outline in its print orientation (x along span, y up the truss) ----------
module rod(a, b, w) { hull() { translate(a) square(w, center = true); translate(b) square(w, center = true); } }

module dovetail(grow = 0) {
  offset(delta = grow) polygon([[0, -DT_ROOT / 2], [DT_LEN, -DT_TIP / 2], [DT_LEN, DT_TIP / 2], [0, DT_ROOT / 2]]);
}

y_lo = BAR / 2;  y_hi = H - BAR / 2;    // chord centre lines

module frame() {
  rod([BAR / 2, y_lo], [bay - BAR / 2, y_lo], BAR);
  rod([BAR / 2, y_hi], [bay - BAR / 2, y_hi], BAR);
  rod([WEB / 2, y_lo], [WEB / 2, y_hi], WEB);                 // end posts
  rod([bay - WEB / 2, y_lo], [bay - WEB / 2, y_hi], WEB);
  rod([WEB / 2, y_hi], [bay / 2, y_lo], WEB);                 // a V of diagonals per panel,
  rod([bay / 2, y_lo], [bay - WEB / 2, y_hi], WEB);           // meeting at the bottom chord's mid-point
}

module panel_2d(kind) {
  difference() {
    union() {
      frame();
      if (kind != "end") for (y = [y_lo, y_hi]) translate([bay - 0.01, y]) dovetail();
    }
    if (kind != "start") for (y = [y_lo, y_hi]) translate([-0.01, y]) dovetail(GAP);
    // half-depth beam notches on the outer edges: underside of the bottom chord, top of the top chord
    translate([bay / 2 - (BEAM + GAP) / 2, -0.01]) square([BEAM + GAP, BAR / 2 + 0.01]);
    translate([bay / 2 - (BEAM + GAP) / 2, H - BAR / 2]) square([BEAM + GAP, BAR / 2 + 0.01]);
  }
}

module panel_print(kind) { linear_extrude(T, convexity = 8) panel_2d(kind); }

// ---------- beam: 10 x 80 x 10, with a half-depth slot (top half) where each side panel passes ----------
module crossbeam() {
  difference() {
    cube([BEAM, W, BEAM]);
    for (y0 = [0, W - T]) translate([-0.01, y0 - GAP / 2, BEAM / 2]) cube([BEAM + 0.02, T + GAP, BEAM / 2 + 0.01]);
  }
}

// ---------- fit coupon: one dovetail tab block and one socket block, 6 mm tall ----------
module coupon() {
  linear_extrude(6) {
    square([20, 20]);
    translate([20 - 0.01, 10]) dovetail();
    translate([40, 0]) difference() { square([20, 20]); translate([-0.01, 10]) dovetail(GAP); }
  }
}

// ---------- assembled preview ----------
function kind_of(i) = i == 0 ? "start" : (i == BAYS - 1 ? "end" : "middle");

module assembly() {
  for (side = [0, W - T], i = [0:BAYS - 1])
    translate([i * bay, side + T, 0]) rotate([90, 0, 0]) panel_print(kind_of(i));
  for (i = [0:BAYS - 1]) {
    x = i * bay + bay / 2 - BEAM / 2;
    translate([x, 0, 0]) crossbeam();                                        // floor beam, slots up
    translate([x, W, H]) rotate([180, 0, 0]) translate([0, 0, 0]) crossbeam();  // top beam, flipped: slots down
  }
}

if (part == "preview") assembly();
else if (part == "start_panel") panel_print("start");
else if (part == "middle_panel") panel_print("middle");
else if (part == "end_panel") panel_print("end");
else if (part == "crossbeam") crossbeam();
else if (part == "coupon") coupon();
else echo(str("unknown part: ", part));
