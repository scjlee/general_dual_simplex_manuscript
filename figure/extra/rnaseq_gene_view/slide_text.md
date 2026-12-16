# Bulk RNA-seq Gene View (`k = 3`, `fig0`–`fig4`) — Slide Text & Notes (for LibreOffice)

Companion text for the schematic-only SVGs/PNGs under `figure/extra/rnaseq_gene_view/`.
All 5 figures share the exact same `100 × 80 mm` canvas and 3D camera (`Sample 2` up, `Sample 3` middle-right, `Sample 1` lower-right; canonical `(S1, S2, S3)` coordinates), pixel-locked for LibreOffice click-through transitions.

## 3-Color Visual Key

- **Black (`#1f2937`):** Observed sample axes, unit/stretched coordinates, and plane normal direction `(1, 1, 1)`.
- **Amber (`#c87200`):** Hidden `k = 3` cell-type cone/triangle and its unknown corners (`CT1`, `CT2`, `CT3` — rows of `H̃`).
- **Green (`#237338`):** Simulated gene rows (`m = 33` illustrative noiseless genes: 3 marker arms + interior background genes), projection rays (`fig1`), and weighted center `c`.
- **Black + green dashed (`fig3`–`fig4`):** Aligned `plane normal = weighted center = √c`.

---

## Figure 0 (Starter) & Figure 1 (Transition) — Cone (`fig0_cone.*`, `fig1_cone.*`)

- **Figure 0 (`fig0_cone.*`):** Starter slide — 33 genes inside the hidden amber cell-type cone, no projection rays.
- **Figure 1 (`fig1_cone.*`):** Click-in transition — adds two green dashed projection rays (`CT2 marker`, `background gene`) showing how row normalization slides each gene straight outward along its ray onto the flat triangle.
- **Slide title:** `Bulk RNA-seq gene view: genes sit inside a hidden cell-type cone`
- **Right-side callout box:**
  - **Scaled expression matrix (`Ṽ = D_a V D_b = W̃ M H̃`):**
  - Axes are observed bulk samples (3 shown; `n` in general).
  - Because samples are mixtures of `k = 3` unknown cell types, all genes lie inside a smaller **hidden cone** spanned by unknown cell-type rays `CT1–CT3` (rows of `H̃`).
- **Bottom footnote:**
  - `Illustrative noiseless k = 3 synthetic gene cloud (33 genes, 3 mixed bulk samples). Shown in 3-sample space for visualization; with n = 100 samples the ambient space is 100-D while the hidden amber triangle stays 2-D. Each gene sits a fraction of the way from (0, 0, 0) to its profile proportional to r_i (scaled uniformly for visibility).`

---

## Figure 2 — Row-Normalized Simplex (`fig2_simplex.*`, `V_ss = D_r^{-1} Ṽ`)

- **Slide title:** `Row-normalized genes lie inside a hidden triangle on the sample plate`
- **Right-side callout box:**
  - **Row profiles (`V_ss = D_r^{-1} Ṽ = B_ss H̃`):**
  - Every gene lands on the flat `sum = 1` sample plane — and strictly inside the **hidden cell-type triangle** (`CT1–CT3`, rows of `H̃`).
  - Marker genes reach toward the unknown cell-type corners (not the sample corners); background genes cluster around weighted center `c`.
- **Speaker note:** We do not know `CT1–CT3` yet — only the measured table and sample totals `(r, c)`. Because `c` does not align with the `sum = 1` plane normal `(1, 1, 1)`, Step 3 stretches the sample axes by `1/√c_j`.

---

## Figure 3 — Stretched Aligned Simplex (`fig3_stretched.*`, `V_ss D_c^{-1/2}`)

- **Slide title:** `Stretch rarer samples more: normal meets weighted center inside the hidden triangle`
- **Right-side callout box:**
  - **Stretched profiles (`V_ss D_c^{-1/2} = B_ss (H̃ D_c^{-1/2})`):**
  - Stretching the sample axes carries the hidden cell-type triangle and all genes linearly together (preserving every gene's mixture weights `B_ss`).
  - The plane normal from `(0, 0, 0)` now hits the weighted center `√c` inside the hidden triangle.
  - *Note:* `Sample 2` has the smallest total (`c_2 = 0.253`), so it stretches most (`1.99×`).
- **Speaker note:** Because `√c` is perpendicular to the entire ambient `(n−1)`-D stretched hyperplane, it is automatically perpendicular to the hidden `(k−1)`-D cell-type sheet inside it — without knowing where the hidden corners lie.

---

## Figure 4 — Weighted Stretched Profiles (`fig4_weighted.*`, `Z = D_r^{-1/2} Ṽ D_c^{-1/2}`)

- **Slide title:** `Weight each gene by its mass r_i before SVD`
- **Right-side callout box:**
  - Positions stay fixed (`V_ss D_c^{-1/2}`); visible green dot area ∝ gene mass `r_i`.
  - For SVD, multiply each stretched gene profile by `√r_i`:
    `Z = D_r^{1/2} (V_ss D_c^{-1/2}) = D_r^{-1/2} Ṽ D_c^{-1/2}`
  - Notice both interior housekeeping genes and markers span low to high mass `r_i`.
- **Next step (after Figure 4):** One SVD of `Z` strips Component 1 (`√c`) and estimates the hidden `(k−1)`-D sheet (and simultaneously the mirrored sample sheet); GDS then estimates the unknown corners (`CT1–CT3` and cell-type profiles) using both views together.
