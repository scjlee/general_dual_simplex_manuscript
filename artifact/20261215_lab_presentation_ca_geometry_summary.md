# Lab Presentation Review & CA–GDS Geometric Intuition Summary (2026-12-15)

- **Lead:** Antigravity (Gemini 4 Neon)
- **Committee audits (all read-only, no experiments/edits, all agents archived):**
  - Round 1 (CA standardization & "stretch → slide → un-slide" audit): `artifact/handoff/20261215-2139_committee_ca_geometry_review.md` → `artifact/handoff/20261215-2139_committee_ca_geometry_review_response.md` (Claude Opus 5.5 `high`, `Advisor - Claude`; Codex GPT-6.3-Astra `high`, `Advisor - Codex` settings with `codex/gpt-6.3-astra`).
  - Round 2 (User sketch, weight intuition, and CA → GDS next step): `artifact/handoff/20261215-2220_committee_weight_intuition_and_next_step.md` → `artifact/handoff/20261215-2220_committee_weight_intuition_and_next_step_response.md` (same two committee models).
  - Round 3 (Line-by-line verification of this summary; all findings below incorporated): `artifact/handoff/20261215-2233_committee_summary_verification.md` → `artifact/handoff/20261215-2233_committee_summary_verification_response.md` (same two committee models).
- **Presentation target:** 25–30 min work-in-progress talk (in a 1-hour lab meeting) for mostly biologists with some bioinformaticians; reviewed draft `261216_group-meeting_GDS.pdf` (15 exported pages, unfinished from slide 25).
- **Canonical notation:** `README.md` lines 90–115 (post-2026-12-10 standardization: column vectors `(a, b)` for scaling factors, `(r, c)` for row/column marginals).

---

## 1. Slide Deck Audit & Must-Fix List (Pages 1–14)

### Structural & pacing adjustments (25–30 min budget)
- Keep the main deck around **23–25 slides** (~10–12 min for intro + problem + CA intro; ~14–16 min for CA geometry + GDS + NB simulation results), reserving 30 min for Q&A with backup slides.
- **Trim pacing on pages 5–8** (historical simplex overview: ~3 min total) so you reach the noisy RNA-seq problem quickly.
- **Add a 1-sentence bridge from page 11 → page 12:** End page 11 with *"Uniform scaling shifts variance toward low-expression genes — under NB noise, how much of that variance is noise, and do we actually need equal totals to keep both triangles linked? Keeping natural totals turns out to be Correspondence Analysis (CA)."*

### Concrete errors, typos, and visual fixes
- **Page 2 (slide 2, ToC):** `solutoin` → `solution`; `Probe:` → `Problem:` (or replace with a plain-English 4-step roadmap); fix nested `1.` sub-numbering.
- **Pages 3–4 (slides 4, 6):** Add `(V)`, `(W)`, `(H)` under `Data Matrix`, `Sig Mtx`, `Prop Mtx`; replace bold `X` with `×`; clarify that complete deconvolution estimates **both** cell-type profiles and sample proportions.
- **Page 8 (slide 12):** Right top box typo `col-norm. V_ss` → **`col-norm. V_fs`**; remove stray vertical mark `|` above the left simplex plot.
- **Pages 9–10 (slides 13, 15):** Title typo `RNK-seq` → **`RNA-seq`** on both slides; pluralize bullets (`45 marker genes, 255 background genes, 100 samples`, add `3 cell types`).
- **Page 9 (slide 13):** Clean stray dots around cropped top schematic and simplify `+ Neg. Binom.` arrow.
- **Page 10 (slide 15):** State subtitle *"After uniform Sinkhorn (DualSimplex)"*; add the **3 outlined colored dots** (true cell-type corners) to the legend; add a 1-line callout noting that noisy low-expression outliers distort the projected feature and sample clouds.
- **Page 11 (slide 17):** `Redistribute` → `Redistributes`. Page 11 alone shows observed-variance redistribution (not signal vs. noise), and multiplicative noise stays mostly signal even after uniform scaling (`figure/fig1/figure1.png` Panel F right). Use a non-prejudging title such as *"Uniform Scaling Shifts Variance Toward Low-Expression Genes — How Much Is Noise?"* (and optionally pair with the **NB** Signal-vs-Noise bar from `figure/fig1/figure1.png` Panel F right, explicitly labeled as NB noise).
- **Pages 12–13 (slides 18, 23):**
  - **Factual count error:** `12 task` → **`13 tasks`** (verified in R from the plotted page 12 table: 13 rows × 4 columns, sum = 1,744); pluralize `4 performers`; fix `Normalization turn count to probability` → `Dividing by total count (1,744) converts counts to joint probabilities`.
  - **Plot label typos:** `Breakfeast` → `Breakfast`, `Main_meal` → `Main meal`.
  - **Missing title on page 13 (slide 23):** Add title (e.g., *"Row & Column Sums Are Baseline Totals (Marginals)"*).
  - **Clarifying `Holidays (9.2% ?)` on page 13:** Without inspecting the primary Thiessen & Rohlinger (1988) questionnaire, avoid claiming "daily chore frequencies" or specifying the respondent unit ("couples"); describe row sums neutrally as **"recorded responses per task"** (Laundry = 176, Repairs = 165, Holidays = 160, Official = 96 — analogous to total gene expression) and column sums as **"recorded responses per performer"** (analogous to sample sequencing depth).
- **Page 14 (slide 24 — upgraded in chat to 2 asymmetric CA maps):**
  - Replaced the original symmetric map (`out/slides_261216/slide-14.png`, where `Holidays`, `Repairs`, `Laundry` sat outside `Jointly`, `Husband`, `Wife`) with **two side-by-side asymmetric maps** (uploaded separately by the user in chat; not saved inside `out/slides_261216/`):
    - Left (Task profiles, row principal + column standard): every task sits inside the convex hull of the projected performer points at its exact weighted average (rounded shares: `Tidying ≈ 43% Wife + 47% Jointly + 9% Alternating + 1% Husband`).
    - Right (Performer profiles, column principal + row standard): every performer sits inside the convex hull of the projected task points at its exact weighted average (rounded top shares: `Wife ≈ 26% Laundry + 21% Main meal + 14% Breakfast + ...`; `Husband ≈ 42% Repairs + 20% Driving + ...`).
  - **Remaining fixes on user's revised Slide 14:** `CA Provide 2 Views...` → `CA Provides Two Views...`; fix `Breakfest` (and red spellcheck squiggle) in the `Wife =` callout box and `Breakfeast`/`Main_meal` in plots; lower arrow opacity (`alpha ≈ 0.45–0.55`) and nudge `Jointly`/`Shopping` to clear overlaps; add `Dim 2 (39.91%)` on right panel; enforce `coord_fixed(ratio = 1)`. *(Note: if drawing a dashed outer triangle connecting `Wife`–`Husband`–`Jointly` on the left panel, mention that `Alternating` sits inside that 2D projection and carries Dim 3 variation, so the 3-corner outline doesn't obscure `Alternating`'s contribution.)*

---

## 2. Committee-Verified Geometric Intuition for CA Standardization

**Core pedagogical shift (unanimous across Opus 5.5 and Astra 6.3):** Keep **"stretch,"** and **DROP "slide → un-slide"** from the main slides (keep radial sliding `√r_i` and the row-duplication / squared-error derivation on a backup slide if someone asks how ordinary SVD implements weighted fitting). Keep every dot on a **flat balanced plate** and show row weight `r_i` as **dot area/stack height**.

### Step 1 — Flatten (`V_ss = D_r^{-1} Ṽ`): Cone → Flat Simplex
- In `Ṽ` (`∑_{ij} Ṽ_{ij} = 1`), every row sum `r_i < 1`, so all rows lie inside a cone below the `sum = 1` plane.
- Dividing row `i` by `r_i` pushes every row onto the flat simplex plane:
  `1·x + 1·y + 1·z = 1` (normal direction `1 = (1, 1, 1)^T`).
- Its mass-weighted center is `c = V_ss^T r` (column marginals). Unless `c ∝ 1` (uniform column marginals), `0 → c` meets the flat plane at an **oblique angle**.

### Step 2 — Square Up / Stretch (`U = V_ss D_c^{-1/2}`): Creating the `90°` Angle
*(Here `U = V_ss D_c^{-1/2}` denotes stretched row profiles, not SVD left singular vectors.)*

- **Why rows stay on a flat plane even though `U` is NOT row sum-to-one:** Setting `u = x/√c_1`, `v = y/√c_2`, `w = z/√c_3` means `x = √c_1 u`, `y = √c_2 v`, `z = √c_3 w`. Substituting into `x + y + z = 1` gives the linear equation:

  `√c_1 · u + √c_2 · v + √c_3 · w = 1`

  Axis stretching is linear (tilts a plane, never curves it). Its axis intercepts are `1/√c_j > 1` on **every** axis (rarest column stretches *farthest* out, commonest column stretches *least*), and its perpendicular normal vector is **`√c`** — matching the new weighted center **`D_c^{-1/2} c = √c`** (`‖√c‖ = 1`).
- **Why the square root (`÷ 1 / ÷ c / ÷ √c`):**

| Positive diagonal axis scaling on `V_ss` | Weighted center | Plane normal | Angle |
|:--|:--|:--|:--|
| `÷ 1` (`V_ss`) | `c` | `1 = (1, 1, 1)^T` | Tilted unless `c ∝ 1` |
| `÷ c` (`V_ss D_c^{-1}`) | `1 = (1, 1, 1)^T` | `c` | Still tilted unless `c ∝ 1` (overshot — swapped!) |
| **`÷ √c` (`V_ss D_c^{-1/2}`)** | **`√c`** | **`√c`** | **Exact `90°`** (halfway in the exponent: geometric mean `√(1 · c_j)`) |

- **Spoken one-liner (Opus):** *"Stretching moves the center one way and the normal the other way; the square root is where they meet."*
- **Polish notes for user's hand sketch (`out/slides_261216/user_sketch_aligned_normal.jpg`):**
  - Conceptually right as a schematic (`old simplex` inner dashed triangle, `new simplex` outer solid triangle, `aligned normal & center` `√c` between `old normal` and `old center` in the scaling exponent — note that in 3D, `√c` need not lie in the 2D plane spanned by `1` and `c` or bisect their angle).
  - **Fix stretch order for the 3-column `housetasks` subtable (`N = 1,490`, distinct from the full 4-column percentages on page 13):** `W = 0.403` stretches least (`1.58`), `J = 0.342` middle (`1.71`), `H = 0.256` most (`1.98`), so `old center` leans toward `W` (sketch had `J` stretched most while leaning `old center` toward `J`).
  - End `old normal` at `(1/3, 1/3, 1/3)` on the dashed triangle, `old center` at `c` on the dashed triangle, and `√c` at exact length `1` on the solid outer triangle with a `90°` square. Label the 3D sketch *"tilt exaggerated"* (real 3-col `housetasks` tilt is ~5° + 5°) and pair with a 2D inset from the 2-column `Wife/Alternating` subtable (`N = 854`, `c = (0.703, 0.297)^T`: arrows at 45°, 33°, 23°) where `90°` is directly visible by eye.

### Step 3 — Weigh ("Stack of Beads" Intuition)
- **Simple bead metaphor (unanimous):** Imagine each count (or batch of observations) as **one bead carrying its task's profile**. **Task A (`100` counts)** = 100 beads stacked at `(0.90, 0.10)`; **Task B (`10` counts)** = 10 beads stacked at `(0.10, 0.90)`. *(Use generic names `Task A`/`Task B`, not `Laundry`/`Repairs`, which both total 162 in 3-col `housetasks`.)*
  - Row normalization shows *where* each stack sits, but hides *how tall* the stack is. **Weight `r_i` is the stack's height** (its share of all 110 beads).
  - The plain average of all 110 beads has first coordinate `(100 × 0.90 + 10 × 0.10) / 110 ≈ 0.827`, giving **`c ≈ (0.827, 0.173)^T`** — so `c` was always the ordinary center of the *beads*, not of the two *spots*.
  - **Splitting invariance (also covers non-integer weights):** Splitting one gene into two identical profiles each carrying half its mass should not change the geometry; mass weighting preserves this, while equal weighting generally does not.
  - **Without weights (`r_i`):** Ordinary uncentered SVD of `U` maximizes squared projections through the origin and generally loses alignment with `√c` (in the 100-vs-10 toy, Axis 1 swings ~58° from `√c`, past the unweighted mean at ~41° and nearly pointing at the 10-count task at ~63°). *(Note: in the noiseless rank-`k` case, plain SVD of `U` still recovers the correct `k`-D linear span — it loses alignment of Axis 1 with `√c`, not the subspace.)*
- **Two anchor lines:**
  - *"Stretching tells us how far apart the dots are. Weighting tells us how much each dot counts."* (Astra)
  - *"Weights are votes. Classical CA gives one vote per count. Uniform Sinkhorn gives one vote per gene (and also moves the dots to match equal row and column totals)."* (Opus)

### Step 4 — One Table, Two Balanced Plates (`Z = D_r^{-1/2} Ṽ D_c^{-1/2}`)
Because `V_ss = D_r^{-1} Ṽ` and `V_fs = Ṽ D_c^{-1}`, the exact same matrix `Z` rewrites symmetrically from either side:

`D_r^{+1/2} (V_ss D_c^{-1/2})  =  Z  =  (D_r^{-1/2} V_fs) D_c^{+1/2}`

| Factor in `Z` | Row (gene/task) plate | Column (sample/performer) plate |
|:--|:--|:--|
| `1/√c` | **squares up** axes (`90°`) | **weighs** dots (mass `c_j`) |
| `1/√r` | **weighs** dots (`1/√r = (1/r) · √r`) | **squares up** axes (`90°`) |

- **Spoken line:** *"Each square root squares up one picture and weighs the dots in the other — CA does not stretch one picture twice; it squares up and weighs both at once."*
- **Two-line proof for bioinformaticians:** `Z √c = √r` and `Z^T √r = √c` — `Z` maps the `90°` normal of one plate directly onto the `90°` normal of the other (`σ_1 = 1`; unique up to simultaneous sign **iff the bipartite support is connected**). Among positive diagonal scalings with the prescribed mass-weighted centers, requiring the `90°` alignment in *both* views simultaneously uniquely pins down the square-root powers up to one overall scalar.
- **Optional centered-residual bridge:** `Z − (√r)(√c)^T = D_r^{-1/2}(Ṽ − r c^T)D_c^{-1/2}` (weighted deviations from independence; proportional to Pearson residuals for raw count tables `Ṽ = counts/N`, though not raw-count Pearson residuals after general GDS scaling).

---

## 3. Recommended 3-Slide Bridge for the Next Step (CA → Generalized DualSimplex)

First prevent one confusion explicitly:

| | Sketch triangle ("plate") | GDS triangle |
|:--|:--|:--|
| Corners | **known** samples (`W, H, J`, or 100 samples) | **unknown** cell types |
| Dimension | `n − 1` (`99` for 100 samples) | `k − 1` (`2` for 3 cell types) |

*(When `n = k = 3`, the ambient and latent **planes** coincide, though the two triangles still differ. Mentioning 4-column `housetasks` — a best-fit 2D sheet approximating a 3D tetrahedron, since Dim 3 carries 11.4% of inertia — or 100-sample bulk RNA-seq makes the dimension reduction visible.)*

1. **Slide A — "100 Samples, But Only a Flat 2D Sheet":**
   - Proportions of 3 cell types sum to 1 (e.g., 20% A, 30% B, 50% C): once two shares are fixed, the third is determined — so 3 components give **at most 2 independent directions of variation** (exactly 2 under the noiseless rank-3 model), regardless of `m` or `n`.
   - Inside the 99-D stretched plate, all noiseless rank-3 dots lie on one **2-D flat sheet** through `√c`; noise adds thickness (and can perturb all directions).
   - SVD of `Z` splits `u_i = √c + δ_i` (`δ_i^T √c = 0`): **Component 1 (`√c`)** is what every dot shares (height `1` for all rows → omit when plotting); **Components 2–3** are the two directions of greatest weighted spread *along the sheet* (**not** cell types); **Components 4+** capture variation outside the fitted rank-3 model.
2. **Slide B — "One SVD, Two Flat Maps — Where Classical CA Stops":**
   - **Gene map (principal coordinates):** `V_ss Ψ^T = U R_{1..k,*}^T = Φ^T Σ_k` (dots = genes; a corner = a perfect marker gene). *(Retain `Σ_k` — do not confuse with standard coordinates `Φ^T`!)*
   - **Sample map (principal coordinates):** `Φ V_fs = Σ_k Ψ` (dots = samples; a corner = a pure sample).
   - **Transition line:** *"SVD tells us which directions the mixtures vary in. Deconvolution asks what they are mixtures of."* (CA stops at the two maps; we may never have measured a pure sample.)
3. **Slide C — "GDS Draws Both Triangles Together":**
   - *(State clearly: exact geometry below holds under the noiseless full-rank-`k` model; with noise, GDS fits an approximate solution.)*
   - **Enclose the dots (`W ≥ 0, H ≥ 0`):** Without noise, every gene dot lies inside the gene triangle and every sample dot lies inside the sample triangle. With noise, the solver penalizes violations of enclosure and of the link (`artifact/20261206_method.md`; note that draft still uses pre-2026-12-10 `(a, b)` marginal notation).
   - **Linked (`Ω M X = Σ_k`):** Under the noiseless rank-`k` model, choosing one triangle fixes the other triangle and component masses `M` (`ΩM = Σ_k X⁻¹`, with `Ω_{1,*} = 1^T`): given `Σ_k`, each corner in one map fixes the **supporting line** of the opposite edge in the other.
   - **Push–pull tension:** Uniformly enlarging one triangle around the balance point **shrinks** the linked triangle on the other map: *"Too small here, and genes fall out. Too big here, and samples fall out over there."* GDS jointly estimates a compatible pair balancing enclosure and the link.
   - **Sinkhorn generalization (linking CA directly to Section 5):** *"Classical CA uses the table's observed totals (the **Expression** marginal scheme in Section 5 — one vote per count). GDS first lets us choose feasible target totals `(r, c)` — changing both the dots' positions and how many votes each gene and sample gets — and runs the exact same geometry. Uniform votes give equal stretch (no tilt) = original DualSimplex."*

### Precision Guardrails ("Do Not Say")
- Do **not** say `Ω M X = Σ_k` *alone* determines the corners. Compatibility + enclosure narrows the choice, but does not guarantee unique recovery of the biological cell types without further identifiability assumptions — say *"estimates"*.
- Do **not** say enclosure and link hold *exactly* under noise (the solver penalizes violations of both).
- Do **not** say *any* totals work (only feasible marginals allowed by the zero pattern; without noise, feasible choices recover the same factorizations after undoing scaling; under noise, target choice changes accuracy → Section 5).
- Do **not** say position inside the sample triangle is the *raw* cell proportion (it is a **scaled** proportion until Sinkhorn scaling is undone).
- Do **not** claim high-read genes are always "clean markers" (many are housekeeping genes, and under NB noise relative variance `1/μ + φ` hits a floor once `φ` dominates), and do not prejudge the uniform-vs-expression comparison before showing Section 5 results.
- Note on ToC 4.1 (*GDS on `housetasks`*): only 4 column dots constrain the sample triangle weakly, and Dim 3 carries 11.4% of inertia (`σ_4 = 0.356`, verified by inline R SVD of the page 12 table during this session; original slide 14 displays `Dim 1+2 = 88.60%`). Frame strictly as a brief toy illustration, or return directly to the 300-gene × 100-sample NB RNA-seq simulation from page 10.

---

## 4. Section 5 (Uniform vs. Expression on NB RNA-seq) & Backup Slides

- **Main Section 5 (3 slides + wrap-up, ~5 min):** *(Note explicitly on the slides that page 10 shows one `300 × 100` simulation, whereas Figure 3 aggregates a separate 20-seed benchmark archive; and state that **Expression** marginals = classical CA's observed totals.)*
  - **Callback to Page 10 (to be generated — do not presume outcome until plotted):** Side-by-side Noisy NB Feature & Sample simplices under Uniform (page 10) vs. Expression marginals, paired with the NB scree plot from `figure/fig3/figure3.png` (Panel C left: Raw, Uniform, Expression only).
  - **Mechanism:** Simplified NB Signal-vs-Noise variance comparison (Before / Uniform / Expression) from `figure/fig3/figure3.png` (Panel B).
  - **Deconvolution accuracy:** NB column only from `figure/fig3/figure3.png` (Panel E: `W` and `H` RMSE across SNR).
  - **Summary & Discussion Prompts:** 3 takeaways + 2–3 open questions to seed the 30-min Q&A.
- **Backup slides for 30-min Q&A:**
  - Full `figure/fig3/figure3.png` (Normal, Poisson, Mul, NB + Landa biwhitening) and `figure/fig2S/figure2S.png` (Homoskedastic & QVF).
  - `figure/fig2/figure2-cone-draft.png` (5-panel cone-to-simplex schematic) and Section 3B of `artifact/20261215_dual_simplex_duality_and_figure2.md` ("one-matrix simultaneity" FAQ).
  - **Weighted-SVD & why `√r_i` appears (technical backup):**
    - *Squared-error derivation (holds for any positive real `r_i`):* For any fitted `Ẑ`, defining `û_i = ẑ_i / √r_i` gives `‖Z − Ẑ‖_F^2 = ∑_i r_i ‖u_i − û_i‖^2`, and `‖Z v‖^2 = ∑_i r_i (u_i · v)^2` — because SVD squares row entries, weighting row `i` by `r_i` requires multiplying row `i` by `√r_i`.
    - *Integer bead-stacking intuition (counts `n_i`, total `N`, `r_i = n_i / N`):* Form the stacked matrix `E` containing `n_i` duplicate rows of each `u_i` (Frobenius norm of block `i` is `√n_i ‖u_i‖`, where `√n_i` is the length of the `n_i`-vector of ones). An orthogonal rotation within each task's observation block collapses the `n_i` copies of `u_i` into one row `√n_i · u_i^T` plus `n_i − 1` zero rows — preserving nonzero singular values and right singular subspaces (while rotating/regrouping left singular vectors; individual right singular vectors remain subject to signs and degeneracies). Because `E^T E = N Z^T Z`, dividing by `√N` yields the rows `√r_i · u_i^T` of `Z` and rescales singular values by `1/√N` (giving `σ_1 = 1`).
    - *Truncation & radial height:* In `Z`, row `i` has normal height `z_i · √c = √r_i` (not necessarily larger Euclidean norm `√r_i ‖u_i‖`). Rank-`k` truncation of `Z` **retaining component 1** preserves both marginals and `û_i · √c = 1` (staying on the affine hyperplane), though reconstructed entries can become negative (leaving the nonnegative simplex).

---

## 5. Scratch Assets & Records Produced in This Session

- **Rendered original slide deck pages (note: `slide-14.png` is the original symmetric map; revised 2-panel asymmetric map was reviewed from chat upload):** `out/slides_261216/slide-01.png` .. `slide-15.png`, `out/slides_261216/text.txt`
- **User's revised hand sketch:** `out/slides_261216/user_sketch_aligned_normal.jpg`
- **Housetasks illustrative geometry examples (SVG + PNG + R-computed JSON at 10 significant digits for 3-col and 2-col subtables):**
  - `out/slides_261216/geom_examples/data.json`
  - `out/slides_261216/geom_examples/make_examples.py`
  - `out/slides_261216/geom_examples/slide15_cone_to_simplex.{svg,png}`
  - `out/slides_261216/geom_examples/slide16a_2d_chisquare_stretch.{svg,png}`
  - `out/slides_261216/geom_examples/slide16b_3d_stretch_to_ca.{svg,png}`
- **Committee handoffs & consensus responses:**
  - `artifact/handoff/20261215-2139_committee_ca_geometry_review.md`
  - `artifact/handoff/20261215-2139_committee_ca_geometry_review_response.md`
  - `artifact/handoff/20261215-2220_committee_weight_intuition_and_next_step.md`
  - `artifact/handoff/20261215-2220_committee_weight_intuition_and_next_step_response.md`
  - `artifact/handoff/20261215-2233_committee_summary_verification.md`
  - `artifact/handoff/20261215-2233_committee_summary_verification_response.md`
