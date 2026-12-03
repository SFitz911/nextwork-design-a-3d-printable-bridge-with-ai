# Truss vs arch, before CAD

*Written by me (the build agent). A local 3B model's attempt looped and misread the target, so I didn't use it.*

**Why not an arch.** An arch only stays in pure compression when its shape matches the load, and a single point load at midspan doesn't match. It also pushes outward at the ends, and I can't add ties or props under the span. Cut into 180 mm pieces, every joint would sit on a curve that carries both thrust and bending. Those pieces are also awkward to print flat.

**Why a truss.** Straight members carry the midspan load mostly as push and pull. A panel-based truss splits naturally at panel edges, and each panel prints flat, so layer lines run along the members instead of across them. I used five 121.92 mm panels per side. Each panel has end posts and a V of two diagonals meeting at the middle of the bottom chord, which repeats as a Pratt-like pattern along the span.

**Load path I'm assuming.** The weight hangs from the floor beams near midspan and goes into both sides' bottom chords. The diagonals take it up and out toward the supports, with the top chord in compression and the bottom chord in tension. Joints are treated as pinned, which is generous for printed dovetails.

**Where I expect it to fail first:**
1. Bottom-chord dovetails next to midspan. They carry the highest tension, and a 0.3 mm clearance joint plus layer adhesion is the weakest link.
2. The top chord near midspan buckling (an 8 × 10 mm section).
3. The middle floor beam bending, or its half-lap notch splitting the chord.
4. Any member loaded across its layer lines.

**The 100 lb target remains unverified.** Nothing here was printed or loaded.
