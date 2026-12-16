# Committee Consensus Response: User Sketch, "Weight" Intuition, and Next-Step Bridge (CA → GDS)

- **Brief:** `artifact/handoff/20261215-2220_committee_weight_intuition_and_next_step.md`
- **Sketch inspected:** `out/slides_261216/user_sketch_aligned_normal.jpg`
- **Members (read-only, no experiments/code/edits, converged in 1 round, both archived):**
  - Claude Opus 5.5 (`high`, profile `Advisor - Claude`, agent `dab732cd-4631-46fc-b19b-10c721277d63`)
  - Codex GPT-6.3-Astra (`high`, `Advisor - Codex` settings with `codex/gpt-6.3-astra`, agent `53334385-122a-4b6e-9d05-4808575e49e3`)

## 1. Unanimous Verdict

Both reviewers converged in Round 1 with zero substantive disagreement:

1. **Sketch (`user_sketch_aligned_normal.jpg`) & `÷1 / ÷c / ÷√c` table:** Conceptually sound, with concrete drawing corrections for stretch order, arrow endpoints, and the meaning of "halfway" (geometric mean / exponent, not angle bisector).
2. **Weight intuition:** Both reviewers independently replaced the torque/squared-error entry point with the exact same concrete metaphor: **weight = a stack of identical beads/observations**. Both also flagged three fixes to the Lead's draft (rename `Laundry`/`Repairs` → `Task A`/`Task B`, correct the unweighted-SVD direction claim, and avoid overclaiming high reads = clean marker / prejudging Section 5).
3. **Next step (CA → GDS):** Both converged on a crisp **3-slide progression** separating the ambient sample "plate" (`n−1` dims) from the hidden cell-type triangle (`k−1` dims), showing what SVD finds vs. leaves open, and explaining GDS via **dual enclosure + coupling (`Ω M X = Σ_k`) + push–pull tension between the two triangles**.

## 2. Sketch & Plane-Equation Fixes (Q1)

- **Stretch order vs. `old center` (Opus visual catch):** In `user_sketch_aligned_normal.jpg`, `J` is stretched most and `H` least while `old center` leans toward `J` (contradicting each other: a common axis stretches *least*). For `housetasks`, `W = 0.403` stretches least (`1.58`), `J = 0.342` middle (`1.71`), `H = 0.256` most (`1.98`), so `old center` leans toward `W`.
- **"Halfway" is multiplicative (geometric mean `√(1 · c_j)`):** Not an angle bisector and need not lie in the 2D plane spanned by `1` and `c`. Say *"between"* or *"halfway in the exponent"* — or Opus's one-liner: *"Stretching moves the center one way and the normal the other way; the square root is where they meet."*
- **Endpoints & 2D inset:** `old normal` meets the dashed triangle at `(1/3, 1/3, 1/3)`; `old center` ends on the dashed triangle at `c`; `√c` ends on the solid purple triangle at exact length `1` with a `90°` square. Because the true `housetasks` tilt is only ~5° + 5°, label 3D drawings *"tilt exaggerated"* and pair with a 2D inset (`Wife/Alternating`, `c = (0.703, 0.297)`: arrows at 45°, 33°, 23°) where `90°` is directly judgeable by eye.

## 3. Simpler "Weight" Intuition & Fixes (Q2)

### Must-fix items in Lead's Section 3 draft
1. **Rename `Laundry`/`Repairs` → `Task A`/`Task B`:** In 3-col `housetasks`, Laundry and Repairs both total `162` (equal weight `0.109`), contradicting a `100` vs `10` toy.
2. **Unweighted SVD Axis 1:** Ordinary uncentered SVD maximizes squared projections through the origin (not the arithmetic mean). In the `100`-vs-`10` toy, Axis 1 swings ~58° from `√c` — *past* the unweighted mean (~41°) and nearly pointing at the 10-count task (~63°).
3. **Qualify the biology paragraph:** High reads do not mean "clean marker gene" (many are housekeeping genes); under NB noise, relative variance is `1/μ + φ` so extra reads stop helping once `φ` dominates; and in GDS, `r` is a **chosen target mass**, not necessarily raw read counts (under uniform Sinkhorn, dots move too so equal weights still balance the plate — save the uniform-vs-expression verdict for Section 5).

### Unanimous simpler explanation: "Weight = a stack of beads"
- Imagine **each count (or batch of 10 observations) is one bead**. Task A (`100` counts) is **100 beads stacked on one spot** `(0.90, 0.10)`. Task B (`10` counts) is **10 beads stacked on another spot** `(0.10, 0.90)`.
- Row normalization shows **where** each stack sits, but hides **how tall** the stack is. **Weight `r_i` is simply the stack's height** (its share of all 110 beads).
- The plain average of all 110 beads is `(100 × 0.90 + 10 × 0.10)/110 = 0.827 = c` — so `c` was always the ordinary center of the *beads*, not of the two *spots*.
- **Why `√r_i` enters `Z` (bioinformatician link):** Running ordinary SVD on a matrix with 100 duplicate rows of Task A and 10 duplicate rows of Task B gives the **exact same axes** as multiplying one row of Task A by `√100` and one row of Task B by `√10` (`(√100)^2 = 100` copies).
- **Two anchor lines:**
  - *"Stretching tells us how far apart the dots are. Weighting tells us how much each dot counts."* (Astra)
  - *"Weights are votes. Classical CA gives one vote per count. Uniform Sinkhorn gives one vote per gene."* (Opus)

## 4. Recommended 3-Slide Explanation of the Next Step (Q3)

First separate the **sketch "plate"** (known sample corners, dim `n−1` = `99` for 100 samples) from the **GDS triangle** (unknown cell-type corners, dim `k−1` = `2` for 3 cell types; in 4-col `housetasks`, a 2D sheet inside a 3D tetrahedron).

### Slide 1 — "100 Samples, But Only a Flat 2D Sheet"
- Three cell types have proportions summing to 1 (e.g., 20% A, 30% B, 50% C): once two shares are fixed, the third is determined — so 3 cell types yield **only 2 independent directions of variation**, no matter how many genes or samples are measured.
- Inside the 99-D stretched plate, all noiseless dots lie on one **2-D flat sheet** through `√c` (noise gives it slight thickness).
- SVD of `Z` splits `u_i = √c + δ_i` (`δ_i^T √c = 0`):
  - **Component 1 (`√c`):** shared by every dot (same height `1` → drop when plotting).
  - **Components 2..k:** directions of greatest weighted spread *along the sheet* (plot axes; **not** cell types).
  - **Components `k+1..`:** noise.

### Slide 2 — "One SVD, Two Maps — Where Classical CA Stops"
- Gene map (`V_ss Ψ^T = Φ^T Σ_k`, principal coords): dots = genes; a corner = a perfect marker gene.
- Sample map (`Φ V_fs = Σ_k Ψ`, principal coords): dots = samples; a corner = a pure cell-type sample.
- **Bridge line:** *"SVD tells us which directions the mixtures vary in. Deconvolution asks what they are mixtures of."* (CA gives the maps, not the hidden corners — and we may never have measured a pure sample.)

### Slide 3 — "GDS Draws Both Triangles Together"
- **Enclose the dots (`W ≥ 0, H ≥ 0`):** Every gene dot must sit inside the gene triangle, and every sample dot must sit inside the sample triangle.
- **Linked (`Ω M X = Σ_k`):** Choosing one triangle fixes the other triangle (and component masses `M` via `ΩM = Σ_k X⁻¹`, with `Ω_{1,*} = 1^T`): each corner on one map fixes the *opposite edge* on the other.
- **Push–pull tension:** Enlarge one triangle around the balance point and the other **shrinks**: *"Too small here, and genes fall out. Too big here, and samples fall out over there."* GDS estimates a compatible pair where both triangles enclose their dots.
- **Closing Sinkhorn hook:** Classical CA uses observed totals (one vote per count). GDS first lets us choose feasible target totals `(r, c)` (how many votes each gene and sample gets) and runs the exact same geometry — with uniform votes giving equal stretch (no tilt) = original DualSimplex.

### Guardrails ("Do Not Say")
- Do **not** say `Ω M X = Σ_k` alone finds the corners (enclosing the dots + nonnegativity narrows the choice; uniqueness still needs near-pure genes/samples — say *"estimates"*).
- Do **not** say enclosure and link hold *exactly* on noisy data (the solver penalizes violations of both).
- Do **not** say *any* totals work (only feasible marginals permitted by the zero pattern; noiseless feasible choices recover the same factorizations after undoing scaling; under noise, target choice changes accuracy → Section 5).
- Do **not** say position inside the sample triangle is the *raw* cell proportion (it is a **scaled** proportion until Sinkhorn scaling is undone).
