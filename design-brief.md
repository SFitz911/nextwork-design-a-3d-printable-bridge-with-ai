# What I'm designing

A bridge that spans exactly two feet (609.6 mm), printed in PLA on a small 180 mm cube printer (the Bambu Lab A1 mini class, 0.4 mm nozzle). It should stay under 500 g of filament and 18 hours of printing in total. The goal I'm working toward is a 100 lb weight hung from midspan, with nothing propping up the span underneath.

Because the span is more than three times the bed size, the real problem is splitting the bridge into parts that print flat, lock together, and don't put a weak joint where the load is highest. Before any CAD I wanted to decide the structural form and say where it is likely to break (`docs/form-reasoning.md`). After that I check the one-piece idea against the bed, build the segmented version, then slice it and test the limits.

The 100 lb figure is a target, not a claim. Slicing only proves the parts can be made within the limits. Whether the bridge can carry the load needs a supervised physical test, which this repo doesn't do.
