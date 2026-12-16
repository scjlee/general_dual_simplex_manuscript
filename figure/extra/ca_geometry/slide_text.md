# CA Geometry Schematic — Slide Titles, Box Text, and Notes (for LibreOffice)

Use with the schematic-only SVGs/PNGs under `figure/extra/ca_geometry/`.
All 5 figures (`fig0`–`fig4`) share the same `100 × 80 mm` canvas and 3D camera (`Husband` up, `Jointly` middle-right, `Wife` lower-right; canonical `(W, H, J)` coordinates), so placing them at the same position across slides creates a locked click-through build.

## Color & Arrow Spec (Consistent Across Figures 0–4)

- **Simplex plane, unit axis vectors, vertex coordinates, and normal arrow:** Purple (`#7b2d8e`; light fill `#e8c4f2`).
- **Task data points, task labels, guide rays, and weighted-center arrow:** Green (`#237338`; guide rays `#5e9c6e`, dark labels `#1a592b`).
- **Merged `√c` arrow (Figures 3–4):** Overlaid purple + green dashed line uniting the simplex normal and data weighted center.
- **Dashed axis extensions:** Light slate gray (`#7c8594`).

---

## Figure 0 (Starter) & Figure 1 (Transition) — Cone (`fig0_cone.*`, `fig1_cone.*`)

- **Figure 0 (`fig0_cone.svg` / `fig0_cone.png`):** Starter slide — 13 tasks inside the cone below the faint reference triangle, **without** projection rays.
- **Figure 1 (`fig1_cone.svg` / `fig1_cone.png`):** Click-in transition — adds the two green dashed projection rays (`Insurance`, `Tidying`) showing how row normalization pushes each task straight outward along its ray onto the flat triangle.
- **Slide title:** `Raw proportions: tasks sit at different depths in a cone`
- **Right-side callout box:**
  - **Joint probability matrix (`Ṽ`):**
  - All entries sum to 1; rows lie inside a cone below the dashed unit simplex.
- **Optional short key (on Figure 1):**
  - Green dot: `Task row in Ṽ (inside cone)`
  - Green dashed arrow: `Projection ray to unit simplex (Step 2)`
- **Bottom footnote:**
  - `3-column housetasks (13 tasks). Alternating omitted; shares recomputed from the remaining 1,490 responses. Distances from origin scaled 6.8× for visibility.`
- **Speaker note:** Each task starts as a row of joint probabilities in `Ṽ`. Each task sits on its own ray, a fraction `6.8 · r_i` of the way from `(0, 0, 0)` to its profile on the triangle; all sit strictly below the `sum = 1` triangle. No normal or center arrow is shown yet because `c` is the *sum* of rows in `Ṽ`, not their weighted center until Step 2.

---

## Text for Figures 2–4

### Figure 2 — Flat Unit Simplex (`fig2_simplex.*`, `V_ss = D_r^{-1} Ṽ`)
- **Slide title:** `Divide by row totals: every task lands on one flat triangle`
- **Right-side callout box:**
  - **Row profiles (`V_ss = D_r^{-1} Ṽ`):**
  - Each row sums to 1; all points lie on the unit simplex.
- **Arrow labels (on schematic):**
  - Purple arrow (ending at `1/3` centroid diamond): `plane normal, direction (1, 1, 1)`
  - Green arrow (ending on simplex at `c` diamond): `weighted center c`
- **Bottom footnote:**
  - `3-column housetasks (13 tasks). Alternating omitted; shares recomputed from the remaining 1,490 responses.`

### Figure 3 — Stretched Aligned Simplex (`fig3_stretched.*`, `V_ss D_c^{-1/2}`)
- **Slide title:** `Stretch rarer categories more: normal meets weighted center`
- **Right-side callout box:**
  - **Stretched profiles (`V_ss D_c^{-1/2}`):**
  - All points still lie on a flat triangle; the normal from the origin now hits the weighted center `√c`.
  - *Note:* `Husband` has the fewest responses (25.6%), so it stretches most (1.98×).
- **Arrow label (on schematic):**
  - Merged purple/green arrow (ending on stretched simplex at split `√c` diamond): `plane normal = weighted center = √c`
- **Speaker note:** Do not say the old `1/3` foot maps to `√c` under the stretch — say *"the weighted center keeps its relative place inside the triangle; stretching tilts the plane so the foot of the normal moves onto it."*

### Figure 4 — Weighted Stretched Profiles (`Z = D_r^{-1/2} Ṽ D_c^{-1/2}`)
- **Slide title:** `Weight each task by its total (one vote per response)`
- **Right-side callout box:**
  - Positions stay fixed (`V_ss D_c^{-1/2}`); dot area ∝ row mass `r_i`.
  - For SVD, multiply each stretched profile by `√r_i`:
    `Z = D_r^{1/2} (V_ss D_c^{-1/2}) = D_r^{-1/2} Ṽ D_c^{-1/2}`
- **Size legend:** Small dot = fewer responses (e.g., `Official`, 50); large dot = more responses (e.g., `Laundry`/`Repairs`, 162; exact visible green area ratio 3.24×, diameter ratio 1.80×; average-mass dot matches Figure 3 size).
