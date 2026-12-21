# Panel 2C vertex box review — Claude Opus 5.5

Agent a5a77bae-02de-4c0f-be61-4a7418e51cc8. Both README suggestions are reflected in the updated caption notes.

**Verdict: pass. The SVG needs no corrections. The figure README has two stale or missing definitions to fix.**

**Figure checks**
- **Titles:** "Feature simplex (rows of V_ss)" and "Sample simplex (columns of V_fs)" are each on one line, don't collide with anything, and match the notation table.
- **Removals:** the scaled factorization line and the side formulas are gone from both the PNG and the SVG text. "First projected coordinate, 1/√T" remains on each side. I took that as a callout, not a side formula.
- **ψ_i, φ_i:** these are correct as transposed rows, with ψ_i in sample space (n) and φ_i in feature space (m). ψ_1 and φ_1 have constant entries 1/√T, so they are normal to the unit-sum planes. Directions 2 and 3 lie in the planes only for uniform sums, so keep the uniformity note.
- **Corners:** h̃_1–h̃_3 sit on the feature simplex and w̃_1–w̃_3 on the sample simplex, as they should.
- **Equations:** these hold for the noiseless rank-k model with compact Σ, and the brace pairs each with the right simplex.

| Equation | Dimensions |
|---|---|
| Ω M X = Φ Ṽ Ψᵀ = Σ | k×k |
| W̃ = D_r Φᵀ Ω (sample) | m×k |
| H̃ = X Ψ D_c (feature) | k×n |

- **Artwork:** the panel is 180 × 59 mm, and the PNG is 4252 × 1394 px, which is 600 dpi. Text runs from about 5.05 to 7.0 pt, and the text I checked stays within the canvas and box.

**Fixes in `figure/fig2/README.md`**
1. Define the new labels: "ψ_i and φ_i are the transposed i-th rows of Ψ and Φ." The figure doesn't define them either, so the caption needs this too. Use the same "transposed row" wording for h̃_j.
2. Delete the sentence defining x_j and ω_j "in the reconstruction labels", because those labels no longer exist.

**Evidence**
- **Opened as an image:** `figure2_C_simple.png` only.
- **Read without viewing:** the SVG as source and through Inkscape bounds queries, and the PDF as text, fonts and page size.
- **Not done:** I did not re-render the SVG. Its text and layout agree with the PNG.
- **Unavailable:** I found no finished Panel C caption and no written record of this latest user request, so I relied on your summary of it.
