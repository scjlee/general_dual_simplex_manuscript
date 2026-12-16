# Committee Review: User's 4-Slide CA Geometry Schematic Draft (`261215_housetask_geometry.pdf`) & Lead's Suggestions

- **Recipients:** Committee — Claude Opus 5.5 (`high`, profile `Advisor - Claude`) and Codex GPT-6.3-Astra (`high`, `Advisor - Codex` settings with user model override `codex/gpt-6.3-astra`).
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
- **Workspace ID:** `wks_f1fc0452fbbda285`
- **Role:** Read-only committee review. Do NOT run any experiments, scripts, or computations. Do NOT edit, create, or delete any files. Do NOT write code.

---

## 1. Context & Files to Inspect (Read-Only)

The user drafted a **4-slide progressive schematic** (`261215_housetask_geometry.pdf`) illustrating Correspondence Analysis (CA) standardization geometry using the 3-column `housetasks` example (`Wife`, `Husband`, `Jointly`; 13 tasks). As the user noted, points are illustrative (not plotted to exact coordinates) and meant for visual intuition in a 25–30 min lab talk for mostly biologists with some bioinformaticians.

Please visually inspect **all 4 pages** (read-only):
1. **Rendered PNGs of the user's draft (200 dpi):**
   - `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/out/slides_261216/housetask_geometry_draft/page-1.png`
   - `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/out/slides_261216/housetask_geometry_draft/page-2.png`
   - `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/out/slides_261216/housetask_geometry_draft/page-3.png`
   - `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/out/slides_261216/housetask_geometry_draft/page-4.png`
   *(Original uploaded PDF: `/home/paseo/.paseo/uploads/upload_10a3c5d1-6d65-4c5b-bc88-754284be23d6/261215_housetask_geometry.pdf`.)*
2. **Previous discussion summary:**
   - `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/artifact/20261215_lab_presentation_ca_geometry_summary.md`
3. **Optional read-only references (if needed; do not run code):**
   - Canonical notation: `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/README.md` (lines 90–115).
   - Previously computed 3-col `housetasks` values (`sub3`, `total = 1490`): `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/out/slides_261216/geom_examples/data.json`.
     - Column marginals `c`: `Wife = 0.403`, `Husband = 0.256`, `Jointly = 0.342` → stretch factors `1/√c_j`: `Wife ≈ 1.58` (least), `Jointly ≈ 1.71` (middle), `Husband ≈ 1.98` (most).
     - Row masses `r_i`: largest are `Laundry = 0.109` (162), `Repairs = 0.109` (162), `Holidays = 0.107` (159); interior examples `Insurance = 0.093` (138), `Main meal = 0.089` (133), `Tidying = 0.074` (111); smallest is `Official = 0.034` (50) — max/min area ratio ≈ `3.24` (radius ratio ≈ `1.8`).
     - Landmark row profiles `V_ss`: `Laundry = (0.963, 0.012, 0.025)`, `Repairs = (0, 0.988, 0.012)` (closest to `Husband`; next closest is `Driving = (0.114, 0.852, 0.034)`), `Holidays = (0, 0.038, 0.962)`.

---

## 2. Lead's Review & Suggestions (Under Committee Audit)

### A. What Already Works Very Well (Keep!)
1. **4-frame progressive animation in one fixed 3D frame:** Changing one conceptual step per slide (`Ṽ` cone → `D_r^{-1} Ṽ` flat simplex → `D_r^{-1} Ṽ D_c^{-1/2}` stretched aligned simplex → `Z` weighted dots on the stretched simplex) is clean, uncluttered, and easy to follow live.
2. **Side/3/4 camera viewpoint:** Keeping `(0,0,0)` on the left and viewing the simplex at an oblique 3/4 angle makes the distance from the origin, the cone volume, and the angular gap between `plane normal` and `center of mass` visible (which a face-on simplex view hides).
3. **Keeping dots on the flat stretched simplex on Page 4 and encoding row weight `r_i` as dot size:** Directly implements the prior pedagogical consensus (dropping radial "slide → un-slide").
4. **Merged purple/green dashed arrow on Pages 3–4:** Visually conveys that the purple `plane normal` and green `center of mass` fused into `√c`.
5. **All 13 tasks present across all 4 pages**, anchored by 3 concrete corner landmarks (`Holidays`, `Repairs`, `Laundry`).

### B. Mathematical & Geometric Issues (Must-Fix)

1. **Page 1 — Wrong matrix name & `center of mass (c)` does not belong to raw `Ṽ`:**
   - Box says `Row probability matrix (Ṽ): All points live in side a cone`.
   - Fix name/typo: `Ṽ` is the **joint probability matrix** ($\sum_{ij}\widetilde{V}_{ij} = 1$), *not* a row probability matrix (rows sum to 1 only on Page 2, $V_{\text{ss}} = D_r^{-1}\widetilde{V}$). Fix `in side` → `inside`.
   - **Remove `plane normal (1, 1, 1)` and `center of mass (c)` from Page 1** (introduce them on Page 2): For the rows $\tilde{\mathbf{v}}_i$ of $\widetilde{V}$, $\mathbf{c} = \sum_i \tilde{\mathbf{v}}_i$ is the **sum** of the row vectors (lying on the simplex), *not* their average/center of mass (their unweighted mean is $\frac{1}{m}\mathbf{c}$, deep inside the cone, and their $r_i$-weighted mean is $\sum_i r_i \tilde{\mathbf{v}}_i \neq \mathbf{c}$). Only after row-normalizing onto the simplex on Page 2 does $\mathbf{c} = \sum_i r_i \mathbf{p}_i$ become the mass-weighted center of mass of the plotted points. Removing both arrows from Page 1 also declutters Page 1 so it focuses solely on "cone below the simplex."

2. **Pages 1–4 — Arrow endpoints & missing `90°` visual cue:**
   - **Pages 1–2:** The green `center of mass (c)` arrow shoots far *past* the purple unit simplex triangle. Because $c_1 + c_2 + c_3 = 1$, $\mathbf{c}$ must **terminate right ON the unit simplex triangle** (mark a clear green dot/star on the triangle!). By contrast, `(1, 1, 1)` has sum 3 and genuinely pierces the simplex at `(1/3, 1/3, 1/3)` — mark that piercing point on the triangle with a small **`90°` right-angle square** (and optionally a tiny oblique-angle cue or arc between `(1,1,1)` and `c` so the audience immediately sees the misalignment!).
   - **Pages 3–4:** The merged arrow `plane normal = center of mass = √c` also shoots far *past* the stretched simplex triangle. Because $\sqrt{\mathbf{c}} \cdot \sqrt{\mathbf{c}} = \sum_j c_j = 1$, the vector $\sqrt{\mathbf{c}}$ has Euclidean length `1` and **terminates EXACTLY ON the stretched simplex triangle** (it is simultaneously the unit normal, perpendicular foot from the origin, and weighted center of mass!). Terminate the arrow right ON the stretched triangle at a marked dot/star, and add a crisp **`90°` square** where it meets the plane (without the `90°` square, the viewer can't see *why* merging the arrows creates orthogonality!).

3. **Pages 2 vs. 3 — Geometric contradiction between `center of mass (c)` direction and axis stretch order:**
   - On **Page 3**, `Husband` stretches farthest (`1/√c_2`), `Jointly` middle (`1/√c_3`), and `Wife` least (`1/√c_1`) — matching real 3-col `housetasks` ($c_{\text{Wife}} = 0.403 > c_{\text{Jointly}} = 0.342 > c_{\text{Husband}} = 0.256$).
   - **Contradiction on Page 2:** Visually, the green `center of mass (c)` arrow runs right alongside/just above the purple `Husband` axis and pierces the pink triangle right next to the `(0, 1, 0)` **`Husband`** corner (far from `Wife`!). That implies `Husband` has the *largest* share $c_2$, directly contradicting Page 3 where `Husband` stretches *most* (smallest $c_2$).
   - **Root cause:** In the current 3D view, `Husband` sits visually between `Jointly` (top) and `Wife` (bottom-right), so tilting `c` downward from `(1,1,1)` makes it graze `Husband`. Furthermore, `Wife` vs `Husband` separation mostly lies along the depth axis rather than up/down on screen.
   - **Two candidate fixes (ask committee which is better):**
     - **Option 1 (Swap axis labels/assignments):** Place the two extreme marginals (`Husband` = smallest $c$, stretches MOST; `Wife` = largest $c$, stretches LEAST) on the **vertical** and **lower-right** axes (e.g., `Husband` vertical UP, `Wife` lower-right, `Jointly` middle/back-right — or `Wife` UP and `Husband` lower-right). Then on Page 2, `c` clearly leans downward toward `Wife` (away from `Husband`), and on Page 3, `Husband` shoots conspicuously upward so the plane visibly tilts downward until its normal meets `c` at `90°` right in the plane of the screen.
     - **Option 2 (Keep current `Jointly`-up axes):** Open the triangle wider (move `Wife` slightly further left/down or `Husband` further back-right) and terminate `c` cleanly ON the lower half of the triangle closer to `Wife` (clearly away from the `Husband` corner).

4. **Page 4 — Reconciling plotted coordinates on the stretched simplex with the formula `Z = D_r^{-1/2} Ṽ D_c^{-1/2}`:**
   - Literally as vectors in $\mathbb{R}^3$, the rows of $Z = D_r^{+1/2} U$ sit at normal height $\sqrt{r_i}$, *not* on the stretched simplex ($\sqrt{\mathbf{c}}^T \mathbf{u}_i = 1$).
   - On Page 4, keeping the dots on the stretched simplex and showing `r_i` as dot area is the **right pedagogical drawing**, but labeling the plot simply `Weighted stretched normalized matrix: Z = D_r^{-1/2} Ṽ D_c^{-1/2}` risks confusing bioinformaticians into thinking the plotted dots *are* the rows of $Z$.
   - **Suggested fix in the Page 4 box + tiny legend:** Explicitly bridge the picture and the matrix:
     - e.g. `Weighted stretched profiles: position = D_r^{-1} Ṽ D_c^{-1/2}, dot mass = r_i`
     - `For SVD: Z = D_r^{+1/2}(D_r^{-1} Ṽ D_c^{-1/2}) = D_r^{-1/2} Ṽ D_c^{-1/2}` *(or simpler phrasing for biologists + formula below)*
     - Add a tiny dot-size legend (`Dot area ∝ row mass r_i`, small = fewer counts, large = more counts).

5. **Page 4 — Subtle biology misconception in dot sizes (all 3 corners huge, interior dots tiny):**
   - On Page 4, the 3 corner dots (`Holidays`, `Repairs`, `Laundry`) are drawn very large while almost every interior dot shrinks to a tiny pinprick.
   - Two issues: (a) tiny pinpricks are hard to see from the back of a seminar room, and (b) in real 3-col `housetasks`, several interior/mixed tasks are nearly as large as the corners (`Insurance` = 138, `Main meal` = 133, `Tidying` = 111 vs corners 159–162; smallest is `Official` = 50, max/min area ratio ≈ 3.2×). Making only the 3 pure-corner tasks huge and all interior tasks tiny could accidentally reinforce the false RNA-seq intuition *"pure markers always have high counts, mixed/housekeeping genes have tiny counts"* (explicitly warned against in the prior summary).
   - **Suggested fix:** Keep dot size range visually readable (e.g., ~2–3× diameter range) and make 1–2 interior dots medium-large too (e.g., `Insurance`, `Main meal`, `Tidying`), with a couple of smaller interior dots (`Official`, `Driving`).

### C. Visual, 3D Depth & Consistency Polish

1. **Page 1 cone clarity:** Currently `Holidays`, `Laundry`, and `Repairs` sit very close to the unit simplex edges already on Page 1 (making `Holidays` barely move from Page 1 → Page 2), and without radial rays it is hard to tell if dots sit in front of, on, or behind the pink triangle. Pull ALL dots noticeably closer to `(0,0,0)` on Page 1 (at varied radial distances reflecting row totals $r_i$), and draw **2–3 faint dashed rays** from `(0,0,0)` through representative dots out to their landing points on the unit simplex on Page 1 → Page 2.
2. **3D depth layering (z-order):** Currently the solid purple `Husband` axis arrow is drawn *in front of* the pink shaded simplex triangle (slicing across the triangle and right over the `Repairs` dot on Pages 3–4), creating an Escher-like optical illusion. Draw the back/interior portion of the axes (inside the cone, behind the simplex) *behind* the semi-transparent pink triangle (or lighter/dashed behind the fill), and keep the triangle edges and surface dots cleanly on top.
3. **Ghost of the old unit simplex on Page 3:** Keeping a faint gray dashed ghost of the Page 2 unit triangle inside the stretched purple triangle on Page 3 (as in the user's earlier hand sketch) immediately makes visible *that every axis stretched outward* ($1/\sqrt{c_j} > 1$) and *which axis stretched most vs least*.
4. **Point identity continuity (`Repairs`):** On Page 2, `Repairs` points to the *second* dot down from `(0,1,0)` (with another dot above it), whereas on Page 3 `Repairs` jumps onto the `Husband` axis as the topmost dot near `Husband`. Keep `Repairs` as the dot closest to the `Husband` corner consistently across all 4 slides (matching `V_ss = (0, 0.988, 0.012)`).
5. **Grammar, notation, & typography:**
   - Page 1: `in side` → `inside`.
   - Pages 2–3: `lay on the simplex` → **`lie on the simplex`**; on Page 3 say `still lie on a flat (stretched) simplex` (so bioinformaticians don't read "the simplex" as the standard sum-to-1 simplex).
   - Page 2: Nudge `(0, 1, 0)` slightly above the `Husband` axis so it doesn't collide with the black dashed line.
   - Pages 3–4: Consider naming subscripts **`c_W, c_H, c_J`** (instead of `c_1, c_2, c_3`) so biologists don't have to map indices 1–3 back to `Wife`, `Husband`, `Jointly` (or label the axes `Wife (1)`, `Husband (2)`, `Jointly (3)`).
   - Pages 3–4: Fix detached square-root overbars (`√ ̅c`) using proper equation/vector radicals; on Page 4 add the missing space after `=` (`Z = D_r^{-1/2} Ṽ D_c^{-1/2}`).
   - Add a small subtle footnote on Pages 1–4: *"Schematic (3-col housetasks): point positions, tilt, and dot sizes exaggerated for visibility."*
6. **Add a 1-line "WHY" headline/subtitle per slide:** Right now the boxes state *what* the matrix is, not *why* each step is done. Adding a crisp top title or 1-line subtitle (e.g., Page 1: raw counts sit in a cone; Page 2: row-normalize onto one flat plate — but `c` is tilted `≠ 90°`; Page 3: stretch rare columns more so normal & center meet at `90°`; Page 4: restore row mass `r_i` as dot weights to balance the cloud at `√c` for SVD) turns the 4 clicks into a self-contained story.

---

## 3. Questions for the Committee

1. **Independent audit of the user's 4-page draft (`page-1.png` .. `page-4.png`):**
   - Did the Lead miss any mathematical, geometric, or visual problems?
   - Did the Lead misread or falsely flag anything on Pages 1–4?
2. **Triage of the Lead's suggestions (keep vs. trim vs. revise):**
   - Which suggestions are **must-fix** vs. **optional polish** vs. **over-engineering** that would clutter slides meant for biologists?
3. **Key design calls (give a clear recommendation on each):**
   - **(a) Fixing the Page 2 `c` vs. Page 3 stretch contradiction & 3D perspective:** Should the user swap axis assignments (Option 1: put `Husband` and `Wife` on the vertical and lower-right axes so the tilt happens cleanly in the plane of the screen), keep `Jointly` vertical (Option 2), or something else?
   - **(b) Page 1 arrows & cone geometry:** Should `plane normal (1,1,1)` and `center of mass (c)` be removed from Page 1? Should the Page 1 simplex triangle stay as a faint reference target with 2–3 dashed projection rays, or appear only on Page 2?
   - **(c) Page 4 (`Z = D_r^{-1/2} Ṽ D_c^{-1/2}` vs. dots on the stretched simplex):** What is the cleanest, shortest callout wording on Page 4 that keeps biologists completely comfortable while staying mathematically honest for bioinformaticians?
   - **(d) 2D `90°` inset & ghosted old simplex:** Should Page 3 include a ghosted gray old unit simplex? And should a small 2D `90°` side-view inset sit on Page 3 itself or stay on a separate companion slide (to avoid cluttering this clean 4-slide animation)?
   - **(e) Recommended exact titles/box text for Slides 1–4.**

---

## 4. Required Output

Return a concise, structured review covering Questions 1–3:
- **Verdict & any catches the Lead missed or got wrong** (citing page numbers and specific visual elements).
- **Prioritized revision list** (Must-Fix vs. Helpful Polish vs. Skip/Simplify).
- **Concrete answers to Design Calls (a)–(e)**, including draft box/title text for Pages 1–4.

This is analysis only. Do NOT edit, create, or delete any files. Do NOT write code.
