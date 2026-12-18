# Committee Review: Full WIP Presentation Slide Deck (`261216_group-meeting_GDS.pdf`, 36 Pages)

- **Recipients:** Committee — Claude Opus 5.5 (`high`, profile `Advisor - Claude`) and Codex GPT-6.3-Astra (`high`, `Advisor - Codex` settings with user model override `codex/gpt-6.3-astra`).
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
- **Workspace ID:** `wks_f1fc0452fbbda285`
- **Role:** Read-only committee analysis. Do NOT run any experiments, scripts, or computations. Do NOT edit, create, or delete any files. Do NOT write code.

---

## 1. Context & Files to Inspect (Read-Only)

The user updated their full work-in-progress lab presentation (`261216_group-meeting_GDS.pdf`, 36 PDF pages covering slide numbers `1, 3–7, 9–38`; slides 2 and 8 skipped/hidden) for a 25–30 min talk (+ ~30 min Q&A) to a lab audience of mostly biologists with some bioinformaticians. The user asked for a thorough review, feedback, and suggestions — plus review by this committee — with **no experiments**.

Please visually inspect the rendered slides directly (do not rely solely on extracted text):

1. **All 36 rendered slide PNGs:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/out/slides_261216_v2/slide-01.png` through `slide-36.png`
2. **Extracted text:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/out/slides_261216_v2/text.txt`
3. **Reference context (as needed):**
   - Canonical notation: `README.md` (lines 90–115)
   - Prior presentation review & CA-geometry consensus: `artifact/20261215_lab_presentation_ca_geometry_summary.md`
   - Figure 3 provenance (for slide 37): `figure/fig3/README.md` and `figure/fig3/figure3.png`

---

## 2. Lead's Review & Suggestions (Under Committee Audit)

### A. Overall Impression, Narrative Arc & Pacing

- **Major strengths:** The deck now tells a complete, compelling, end-to-end story (bulk deconvolution → historical simplex → NB noise breaking uniform Sinkhorn → variance redistribution → CA on `housetasks` → 3D CA geometry → DualSimplex in CA space → NB simplex & RMSE rescue → takeaways). Keeping the main talk focused on **Uniform Sinkhorn vs. CA** (without overloading biologists with all GDS variants) is smart cognitive discipline. The custom 3D schematics on slides 26–32 (adopting flat plate + dot-area weighting) and the side-by-side `Pure Data / Sinkhorn / CA` simplex comparison (slide 36) + clean 2-method RMSE plot (slide 37) are standout visuals.
- **Pacing:** 36 PDF pages collapse to ~18–20 distinct content slides once build steps (slides 16–18, 19–23, 26–28, 31–33) are grouped — very reasonable for 25–30 min if slides 3–12 stay brisk (~6–7 min).
- **Biggest conceptual gap — the jump from slide 33 → slide 34:**
  - Slide 33 ends with *"CA Find Simplex Planes via Standardized Data"* showing 3D stretched simplices whose corners are **known** performers (`Wife/Husband/Jointly`) or **known** tasks (`Laundry/Finances/Repairs`).
  - Slide 34 immediately jumps to *"DualSimplex can Find Vertices in the CS Space"* showing 2D `dim2` vs `dim3` plots with optimization trajectories converging to `component1..3`.
  - Three missing links happen silently in that jump:
    1. **SVD & "where did `dim1` go?":** Never explains that SVD of $Z$ puts the shared $90^\circ$ center ($\sqrt{\mathbf{c}}$ / $\sqrt{\mathbf{r}}$) in Component 1 (`dim1`, dropped when plotting) and maps the flat spread onto `dim2, dim3` — and never reconciles why slide 24 calls the axes `Dim 1 (48.69%) / Dim 2 (39.91%)` while slides 34–36 call them `dim2 / dim3`.
    2. **Ambient plate vs. hidden cell-type triangle:** Never separates the `(n-1)`-D ambient sample/performer simplex from the `(k-1)`-D latent cell-type simplex inside it.
    3. **How DualSimplex finds the vertices:** Never states the dual-enclosure (`W ≥ 0, H ≥ 0`) + coupled link ($\Omega M X = \Sigma_k$, push–pull tension between row and column triangles) principle, nor explains what the grey trajectories on slide 34 represent.
- **Secondary narrative gaps:**
  - **Slides 16–18 → 19:** Shows *observed* variance shifting toward low-expression genes, but does not state explicitly *why* that hurts under NB noise (low-expression genes carry higher relative noise variance / lower SNR).
  - **Slide 38 (Takeaways):** Currently has 3 short bullets and ~65% blank whitespace. For a WIP lab meeting with 30 min Q&A, adding a compact **"Next Steps / Generalization"** block (mentioning that Uniform Sinkhorn and CA are two instances of choosing target marginals `(r, c)` in Generalized DualSimplex, plus upcoming real bulk RNA-seq benchmarks / open questions) would better invite discussion.

### B. Mathematical, Scientific & Provenance Issues (Must-Fix)

1. **Slide 30 (p.28) — Critical mathematical error in callout box:**
   - Box says: `“Standardized” matrix (Z = D_r^{1/2} Ṽ_ss D_c^{-1/2}): All points still lay on the simplex`.
   - **Why wrong:** Rows of $Z$ are $\mathbf{z}_i = \sqrt{r_i}\,\mathbf{u}_i$, which satisfy $\mathbf{z}_i \cdot \sqrt{\mathbf{c}} = \sqrt{r_i} < 1$ — they do **not** lie on the stretched simplex plane! The *diagram* correctly keeps dots at $\mathbf{u}_i$ on the stretched simplex with dot area encoding $r_i$. The text must separate the weighted-dot visual representation on the simplex from the algebraic matrix $Z$ fed to SVD (where mass weight $r_i$ enters as $\sqrt{r_i}$ because SVD squares entries).
2. **Slide 6 (p.5) — Incomplete definition of complete deconvolution:**
   - Shows red `?` on both `Sig Mtx` (`Unknown 1`) and `Prop Mtx` (`Unknown 2`), yet bottom-right text says only *"Deconvolution is to estimate cell composition of each sample."* Should state estimating *both* cell-type signatures and sample proportions.
3. **Slide 7 (p.6) — Visual & dimensional mismatch in `H`:**
   - `V` has 5 columns (`s1..s5`) while `H` has 6 columns (`s1 s2 s3 s4 ... sN`); `H` suddenly switches from mixed golden proportions (slides 4–6) to a binary/one-hot yellow-and-grey matrix (contradicting slide 5's `.6, .3, .1`!); and label changes from `Prop Mtx` to `Cell Type Matrix: H` instead of `Proportion Matrix: H`.
4. **Slides 19–33 — Undefined symbols & notation mismatch with `README.md`:**
   - $\widetilde{V}$, $\mathbf{r}$, $\mathbf{c}$, $D_r$, $D_c$ appear on slides 26–30 without first being tagged next to "joint probability", "Row sums", and "Column sums" on slides 20–23 (and $D_r, D_c$ are never defined as diagonal matrices).
   - Slides 27–33 write $\widetilde{V}_{\text{ss}}, \widetilde{V}_{\text{fs}}$ (with tilde), inconsistent with slide 12 and canonical `README.md` ($V_{\text{ss}}, V_{\text{fs}}$, no tilde).
5. **Slides 26–32 — Unlabeled 3D slices, radial rescaling, and missing visual cues:**
   - Slides 26–31 silently drop `Alternating` (`13 × 3` subtable) for 3D plotting, while slide 32's right panel uses a *different* 3D slice (`3 × 4` subtable: `Laundry, Finances, Repairs` × 4 performers including `Alternating`). Need brief slice labels so the audience does not assume both panels depict the exact same 3×3 matrix.
   - Slide 26 visually rescales radial depths of raw joint probabilities (actual $r_i \approx 0.03\text{–}0.11$, whereas `Repairs`/`Laundry` are drawn ~80% out toward the unit simplex) — fine as a schematic, just avoid claiming literal probability scale.
   - Slide 27 (p.25): top-right box already says `Row-normalized matrix ... All points lay on the simplex` while the plotted dots are still *inside* the cone with arrows pointing outward (they only reach the simplex on slide 28).
   - Slide 29 (p.27): adding a $90^\circ$ right-angle square at `√c` makes perpendicularity readable in 3D perspective.
   - Slide 30 (p.28): dot size encodes task weight $r_i$, but no legend/callout explains that dot size = task mass $r_i$!
6. **Slides 14–15, 36, 37 — Scaling labels & benchmark provenance:**
   - Slides 14–15 do not state *"After uniform Sinkhorn (DualSimplex)"* and omit the 3 outlined colored dots (true cell-type corners) from the legend.
   - Slide 36 (`Pure Data | Sinkhorn | CA`): `Pure Data` is actually Uniform Sinkhorn on pure data (identical to slides 14–15) — clarify column labels (e.g., `Pure Data (Sinkhorn)`, `Noisy (Sinkhorn)`, `Noisy (CA)`).
   - Slide 37 (`Deconvolution error`): this is the `Pure signal` + `NB noise` (`SNR = ∞, 100, 10, 1`) subset of `figure/fig3/figure3.png` Panel E (**20-seed benchmark** from `/data/k3_simulation_balanced-population.rds`), not the single `300 × 100` simulation on slide 36. Note the 20-seed benchmark and briefly explain `SNR` (and note `"CA"` vs `"CA Scaling"` since classical CA uses marginal standardization rather than iterative Sinkhorn scaling).
7. **Slide 34 (p.32 — `housetasks` DualSimplex fit):**
   - `Repairs`, `Holidays`, `Wife`, `Husband` sit slightly outside `component1..3` (because 4-column `housetasks` has a 3rd dimension carrying 11.4% inertia and 3 components fit an approximate rank-3 simplex). Drawing the estimated triangle edges and noting this is a 3-component approximation prevents confusion.

### C. Concrete Typos, Grammar & Visual Bugs

- **p.3–6 (s.4–7):** Bold `X` instead of `×`; p.4 (s.5) arrow crosses `s3`; p.5 (s.6) stray italics on *"of Bulk"*.
- **p.7–10 (s.9–12):** *"Simplex Method"* → *"Simplex Methods"*; **p.10 (s.12)** **`col-norm. V_ss` → `col-norm. V_fs`** and stray `|` tick at top left above left plot.
- **p.11–13 (s.13–15):** **`RNK-seq` → `RNA-seq`** on all 3 slides; pluralize `45 marker genes`, `255 background genes`, `100 samples`, add `3 cell types`; p.11 (s.13) stray crop dots & `V* + Neg. Binom. → ε = V` visual ambiguity.
- **p.14–16 (s.16–18):** `Redistribute` → `Redistributes`.
- **p.17–21 (s.19–23):** **p.17 (s.19) says `12 task` while p.18–21 (s.20–23) say `13 task`** (flips mid-build — fix all to `13 tasks`, `4 performers`); `Normalization turn count to joint probability` → `turns counts into joint probabilities`; drop `?` in `Holidays (9.2% ?)`; fix `Breakfeast` → `Breakfast` and `Main_meal` → `Main meal` across all `housetasks` plots (p.17–23, p.32–33).
- **p.22–23 (s.24–25):** `Wife =` callout overlaps right panel `0` tick; mild label overlaps (`Jointly`/`Dishes`/`Shopping`); p.23 (s.25) *"How CA Produces such Paired Flat Views without Sinkhorn?"* → *"How Does CA Produce Paired Flat Views without Sinkhorn?"*.
- **p.24–31 (s.26–33):** p.24 (s.26) `in side` → `inside`; p.25–28 (s.27–30) `Push` → `Pushes`, `lay` → `lie`; p.28 (s.30) `Weighting Task` → `Weighting Tasks`; p.30–31 (s.32–33) `←` → `=` (or symmetric right-hand derivation); p.31 (s.33) `CA Find` → `CA Finds`.
- **p.32–33 (s.34–35):** **`CS Space` → `CA Space`** in title on BOTH slides; severe text overlaps (`Laundry`/`Main_meal`, `Tidying`/`Dishes`/`Shopping`, `Wife`/`component1`, `Jointly`/`component2`); **`Husband` clipped off right edge (`Husban`)**.
- **p.34 (s.36):** **Bottom-right slide number clipped (`6` instead of `36`)!** `Preserve` → `Preserves`; pluralize bullets and add legend.
- **p.35 (s.37):** `Improve Deconvolution Error` → `Reduces Deconvolution Error` (or `Improves Deconvolution Accuracy`).
- **p.36 (s.38):** `will distort ... and favors` → `distorts ... and amplifies`; `find` → `finds`.
- **Global layout issue — black transition banners (p.16/s.18, p.23/s.25, p.31/s.33, p.33/s.35):** Full-width solid black boxes sit right over plots and clip labels (`% observed variance`, `Husband =`, `Husband`/`Finances`). Suggest either dimming the full slide behind a centered card, moving banners to clean whitespace, or using clean divider slides.

---

## 3. Questions for the Committee

1. **Audit Lead's findings:** Did the Lead get every mathematical, scientific, visual, and typo call right? Push back on anything overstated, nitpicky, or incorrect.
2. **What did the Lead miss?** Visually inspect `out/slides_261216_v2/slide-01.png` .. `slide-36.png` independently and flag any additional mathematical errors, misleading visuals, plot artifacts, missing explanations, or audience-comprehension pitfalls (for both biologists and bioinformaticians).
3. **Prioritized action plan (given limited prep time before the talk):** Group all fixes into:
   - **Tier 1 (Must-fix before presenting):** Factual/mathematical errors, glaring typos, clipped labels/numbers, or broken logic.
   - **Tier 2 (High-impact conceptual/visual upgrades):** E.g., the slide 33 → 34 bridge (exact concrete recommendation for 1–2 slides or edits), banner styling, slide 38 WIP framing.
   - **Tier 3 (Nice-to-have polish / backup slides for 30-min Q&A):** What backup slides or verbal talking points would best prepare the speaker for lab Q&A?

Return a concise, structured review with slide numbers (`p.# / s.#`), verdicts on the Lead's points, any newly caught issues, and your prioritized Tier 1–3 recommendations.

This is analysis only. Do NOT edit, create, or delete any files. Do NOT write code.
