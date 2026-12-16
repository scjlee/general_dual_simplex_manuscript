# Committee Review: Figure 2 Cone-to-Simplex Draft

- **Recipients:** Committee — Claude Opus 5.5 (`high`, profile `Advisor - Claude`) and Codex GPT-6.3-Astra (`high`, `Advisor - Codex` settings with user model override `codex/gpt-6.3-astra`).
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
- **Workspace ID:** `wks_f1fc0452fbbda285`
- **Role:** Read-only committee analysis. Do NOT run any experiments, scripts, or analyses. Do NOT edit, create, or delete any files.

## 1. Context and User Prompt

The user created a new 5-panel Figure 2 draft adding a starting cone panel so the figure tells a 4-step geometric narrative (addressing the supervisor's "cone in one matrix vs. two flat slices" geometric point documented in `artifact/20261215_dual_simplex_duality_and_figure2.md` §3B):

1. All row and column points live in cones (`H̃` and `W̃` rays).
2. Row and column normalizations push points to simplex planes.
3. Our method finds a single decomposition and projections (`Z` → `Φ, Ψ`).
4. Projecting to the subspace reduces the normalized data to `(k − 1)`-dimensional simplex planes.

The user also proposes filling the `H̃` and `W̃` cones in Panel A with the same orange and blue colours used for the feature and sample simplices, so the reader can "feel" the geometry change: **from a 3D pyramid (cone), to a tilted plane in space, finishing in a flat 2D sheet**.

The user asked us to review the draft, provide suggestions, and then run a committee of Opus 5.5 (`high`) and GPT-6.3-Astra (`high`) to discuss:
- `artifact/20261215_dual_simplex_duality_and_figure2.md`
- The Lead's review and suggestions (Section 3 below)
- The user's new Figure 2 draft

## 2. Files to Inspect (Read-Only)

1. Summary document: `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/artifact/20261215_dual_simplex_duality_and_figure2.md`
2. User's new Figure 2 draft (PDF): `/home/paseo/.paseo/uploads/upload_7f3e4f2b-b9c9-4d1a-ad49-5cf08f5ab50e/261214_figure2_draft.pdf`
3. Poppler 300-dpi PNG renders of the exact same PDF (preserving all combining tildes; use these for direct visual inspection):
   - Full page: `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/out/fig2_draft_review/261214_figure2_draft.png`
   - Top crop (Panels A–B + top of C): `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/out/fig2_draft_review/draft_panels_ABC_top.png`
   - Bottom crop (Panels C–E): `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/out/fig2_draft_review/draft_panels_CDE_bottom.png`
4. Canonical manuscript notation: `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/README.md` (lines 90–115)
5. Current promoted Figure 2 and previous committee comparison draft (for continuity and math fixes):
   - `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/figure2.png`
   - `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/figure2-proposed.png`
   - `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/caption_notes_proposed.md`

## 3. Lead's Review and Suggestions (to Critique and Refine)

### A. What works well
1. **The cone → tilted plane → flat sheet progression is a genuine conceptual upgrade.** It directly resolves the "one-matrix simultaneity" objection from `artifact/20261215_dual_simplex_duality_and_figure2.md` §3B: in a single generally scaled matrix `Ṽ = W̃ M H̃`, rows and columns live simultaneously in two `k`-ray cones (at varying row/column sums `r_i`, `c_j`), not yet on flat planes. Normalizing rows or columns slices each cone onto its simplex plane; one SVD of `Z` then projects both normalized views onto flat `(k − 1)`-D coordinate sheets with rigidly linked corners.
2. **Filling the Panel A cones in orange and blue is a strong visual idea**, provided the cones are shaded as translucent 3D pyramids (e.g., subtle multi-face opacity shading fading smoothly outward along the open rays, back ray lighter/dashed) rather than a flat uniform polygon fill, so 3D depth reads immediately and dots inside remain legible.

### B. Mathematical, geometric, and narrative issues caught in the draft
1. **Panel B broken-line symbol (`—/ /—`) risks implying that duality itself is broken.**
   - *Diagnosis:* Under general `(r, c)`, row normalization (`V_ss = D_r⁻¹ Ṽ`) and column normalization (`V_fs = Ṽ D_c⁻¹`) yield **two different, non-proportional matrices** (`V_ss ≠ const · V_fs`, unlike uniform Sinkhorn scaling where `V_ss = (m/n) V_fs`), so neither alone yields both planes via one ordinary SVD. That tension motivates Panel C.
   - *Risk:* An unlabeled circuit-breaker symbol (`—/ /—`) between the two boxes looks like "the two simplices are disconnected/unlinked", contradicting the figure title ("preserves linked dual simplices") and Pillar A/B (`D_r V_ss = Ṽ = V_fs D_c`, shared components and weights `M`).
   - *Suggestion:* Replace the ambiguous `—/ /—` icon (or explicitly label what separates vs. links them). Show cleanly that row and column normalizations produce **two separate flat matrices** (`V_ss = D_r⁻¹ Ṽ` and `V_fs = Ṽ D_c⁻¹`, non-proportional in general) that remain linked by known totals (`D_r V_ss = Ṽ = V_fs D_c`, or "Same components, same weights `M`; linked by **r, c**").
2. **Panel A cone geometry, radial dot scale, and visual consistency with Panel B:**
   - *Unit-sum scale nuance:* Panel A's center box states `∑_{ij} Ṽ_{ij} = 1`. Under `∑ Ṽ_{ij} = 1`, every row sum `r_i` and column sum `c_j` is strictly `< 1` (in fact `∑_i r_i = 1`, `∑_j c_j = 1`), while the generator vectors `h̃_t` and **w̃_t** have sum `1`. Therefore, in `Ṽ`, all feature/sample points strictly lie *between the origin and the sum-to-1 plane* (`0 < r_i < 1`, `0 < c_j < 1`), and normalization pushes them **outward** along their rays onto the triangle `h̃₁–h̃₂–h̃₃` (or **w̃₁–w̃₂–w̃₃**). (By contrast, in unnormalized `V` or unscaled `D_a V D_b`, points can lie both closer and farther than sum 1.)
   - *Cloud & ray consistency:* Right now Panel A has ~20 generic dots scattered near the top of the rays (different from Panel B's Y-shaped feature cloud and triangular sample cloud), and lacks arrows from the center box (`Ṽ = W̃ M H̃`) showing that both cones come from the *same* `Ṽ`. Generating Panel A's dots from the *same* 3D ray directions and barycentric clouds as Panel B — just scaled radially along their rays by varying `r_i` / `c_j` — and using the exact same viewing angle and ray geometry as Panel B (where the dotted rays from the origin to the 3 corners are already drawn!) will make "cone → plane slice" visually unmistakable.
   - *Box naming & vector typography:* Calling the header boxes `Feature cone H̃` and `Sample cone W̃` conflates the cone with the factor matrix (`H̃` / `W̃`). Prefer `Feature cone` (subtitle `each dot is a feature`; footer `Dots: rows of Ṽ` / `Rays: rows of H̃`) and `Sample cone` (`each dot is a sample`; footer `Dots: columns of Ṽ` / `Rays: columns of W̃`), mirroring Panel B. Also fix typography: per `README.md` line 92, column vectors (**w̃₁, w̃₂, w̃₃**, **ω₁, ω₂, ω₃**) are bold, whereas row vectors (`h̃₁, h̃₂, h̃₃`, `x₁, x₂, x₃`) are regular weight. Panel A accidentally bolded `h̃₁, h̃₂, h̃₃`.
3. **Panel B duplicates the normalization arrows/labels and has minor wording issues:**
   - "Row normalization" and "Column normalization" currently appear *twice* — once on the vertical arrows from A → B, and again inside two large horizontal boxes in Panel B pointing into the left/right simplices. That creates competing inputs into Panel B's simplices and wastes vertical space.
   - Grammar nits: `Feature flatten to a plane` → `Features flatten to a plane`; `Sample flatten to a plane` → `Samples flatten to a plane`; `Normalizations separately push points to simplex planes` → e.g. `Row and column normalizations each flatten a cone onto a simplex plane`.
4. **Panel C still carries the old mathematically inconsistent schematic from `figure2.png` (and visually bypasses the `Z` decomposition box):**
   - The draft was built from `figure2.png` rather than `figure2-proposed.png`, so Panel C reverts to congruent identical triangles (`X` and `Ω` having the same coordinates), which violates `Ω M X = Σ_3` for any positive `σ₂, σ₃` (`artifact/20261215_dual_simplex_duality_and_figure2.md` §4). Panel C should adopt the committee-verified exact coupled pair from `figure2-proposed.png` (and nudge `x₃` slightly inside the yellow box border).
   - Visually, the vertical arrows `Map to plane (axes ψ₂, ψ₃)` and `Map to plane (axes φ₂, φ₃)` run straight from Panel B's simplices into Panel C's 2D sheets, bypassing the top center box (`One decomposition of Ṽ estimates both simplex planes`). Connecting `Ψ` leftward to the feature projection (`V_ss Ψᵀ`) and `Φ` rightward to the sample projection (`Φ V_fs`) will make steps 3 and 4 visually connected and explicit.
5. **Vertical page budget (5 stacked panels A–E):**
   - The 4-panel `figure/fig2/figure2.svg` is already `180 × 182 mm`. The 5-panel draft scales to `~220–233 mm` tall at `180 mm` width, pushing close to Nature/Genome Biology single-page limits (leaving little room for a caption on the same page). Removing the duplicated normalization boxes/arrows between A and B and tightening Panels A–C can recover ~20–25 mm so the 5-panel layout sits cleanly around `180 × 205–210 mm`.

## 4. Specific Questions for the Committee to Debate and Resolve

Please evaluate the summary `.md`, the user's draft, and the Lead's review above. Challenge any part of the Lead's review where you disagree or see a better solution! Specifically address:

1. **Mathematical accuracy & conceptual clarity of the 4-step narrative (A → B → C):**
   - Is every mathematical statement/visual in Panels A–C accurate under the noiseless rank-`k` model (`README.md`) and consistent with `artifact/20261215_dual_simplex_duality_and_figure2.md`?
   - For Panel A's dots: given `∑_{ij} Ṽ_{ij} = 1`, should the illustrative dots lie **strictly closer to the origin than the `sum = 1` tips `h̃_t, w̃_t`** (`0 < r_i, c_j < 1`, mathematically faithful to `Ṽ` having unit grand total, where normalization scales outward), OR should Panel A depict general nonnegative points both inside and beyond `h̃_t, w̃_t` (illustrating general radial projection "inward or outward" onto `sum = 1`), and how should the cone/rays/tips be drawn to avoid any false impression?
   - Does the 3D schematic (`n = 3, k = 3`) introduce any misleading conflation between the `(n − 1)`-dimensional `sum = 1` hyperplane and the `(k − 1)`-dimensional simplex plane inside it (for `n > k`), and how should the figure/caption handle this cleanly without math jargon?
2. **How to design Panel B's center (the `—/ /—` symbol vs. Bayes/non-proportionality link) and the A → B → C arrow topology:**
   - Should the broken-line `—/ /—` symbol be dropped, replaced, or kept with an explicit label? What is the clearest, lowest-clutter way for quantitative biologists to understand BOTH (a) why separate row/column normalizations give two non-proportional flat matrices (`V_ss` vs. `V_fs`) under general `(r, c)`, AND (b) how they stay linked (shared `Ṽ`, `M`, `D_r V_ss = Ṽ = V_fs D_c`) and get unified by one SVD of `Z` in Panel C?
   - Should `V_ss = D_r⁻¹ Ṽ` and `V_fs = Ṽ D_c⁻¹` (and/or the geometric mean `Z_{ij} = √((V_ss)_{ij}(V_fs)_{ij})`) appear in the figure itself, or stay in the caption to avoid equation overload?
   - How should arrows flow across A → B → C so there is no duplicated "row/column normalization" and no visual bypass of the `Z` decomposition box?
3. **Orange/blue cone fill in Panel A and Panel C coupled-triangle highlight:**
   - Best visual strategy for filling the orange/blue cones in Panel A so the transition "3D pyramid → tilted plane in space → flat 2D sheet" reads effortlessly without looking flat or cluttered.
   - In the new Panel C, we should definitely use the exact coupled non-congruent triangles from `figure2-proposed.png` — but with 5 panels now, should we **keep or drop** the orange corner-to-opposite-edge highlight (`x₁` ↔ **ω₂–ω₃**) from `figure2-proposed.png`?
4. **Layout, panel structure (5 panels A–E vs. merged A+B), and page budget:**
   - Should we keep 5 distinct panels (A–E) tightened to ~205–215 mm tall, or merge A and B into a tighter 2-stage Panel A (keeping A–D)? Which serves the manuscript and target journals (*Nature Methods* / *Nature Communications* / *Genome Biology*) best?
5. **Any missed flaws or better ideas** in `artifact/20261215_dual_simplex_duality_and_figure2.md`, the draft, or the Lead's review.

## 5. Required Output

Return a concise, well-structured critique covering Questions 1–5, clearly flagging where you **agree** with the Lead, where you **disagree or refine**, and your **concrete recommended layout and text** for Panels A–C (and overall A–E structure).

This is analysis only. Do NOT edit, create, or delete any files. Do NOT write code.
