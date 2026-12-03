// One-piece concept I drew first: two Pratt-truss sides tied by floor beams, full 609.6 mm span.
// It is deliberately unsegmented, to show it cannot fit a 180 mm printer.
L = 609.6;      // span, mm (2 ft)
W = 80;         // outside width
H = 65;         // truss depth
T = 8;          // side-frame thickness
BAR = 10;       // chord bar size
WEB = 8;        // web member size
BAYS = 5;
bay = L / BAYS;

module bar(p, q, s) {            // straight member between two points in the XZ plane of a side
  hull() { for (pt = [p, q]) translate([pt[0] - s / 2, 0, pt[1] - s / 2]) cube([s, T, s]); }
}

module pratt_side() {
  cube([L, T, BAR]);                                   // bottom chord
  translate([0, 0, H - BAR]) cube([L, T, BAR]);        // top chord
  for (k = [0:BAYS]) bar([k * bay + (k == 0 ? WEB / 2 : k == BAYS ? -WEB / 2 : 0), BAR / 2],
                         [k * bay + (k == 0 ? WEB / 2 : k == BAYS ? -WEB / 2 : 0), H - BAR / 2], WEB);  // verticals
  for (k = [0:BAYS - 1]) {                             // diagonals lean toward midspan (Pratt)
    lo = (k + 0.5 < BAYS / 2) ? k + 1 : k;
    hi = (k + 0.5 < BAYS / 2) ? k : k + 1;
    bar([lo * bay, BAR / 2], [hi * bay, H - BAR / 2], WEB);
  }
}

intersection() {                                       // trim member ends to the 609.6 mm envelope
  cube([L, W, H]);
  union() {
    pratt_side();
    translate([0, W - T, 0]) pratt_side();
    for (k = [0:BAYS - 1]) translate([k * bay + bay / 2 - BAR / 2, 0, 0]) cube([BAR, W, BAR]);   // floor beams
  }
}
