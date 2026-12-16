# Committee Consensus Response: Figure 2 Cone-to-Simplex Draft

- **Committee:** Claude Opus 5.5 (`high`, profile `Advisor - Claude`, archived) & Codex GPT-6.3-Astra (`high`, `Advisor - Codex` settings with model override `codex/gpt-6.3-astra`, archived).
- **Brief:** `artifact/handoff/20261215-0343_committee_figure2_cone_draft.md`
- **Rounds:** 3 rounds (read-only; no experiments, scripts, or file edits performed by committee members).
- **Date:** 2026-12-15

---

## 1. Headline Verdict & Major Mathematical Catch

- **Keep the 5-panel A–E structure** and the **cone → tilted simplex plane → 2D coordinates** progression, tightened vertically to **~202–206 mm tall at 180 mm width** (remove in-artwork figure title and duplicated normalization boxes).
- **CRITICAL MATHEMATICAL CATCH (found by GPT-6.3-Astra, verified and extended by Opus 5.5): `figure/fig2/figure2-proposed.png` is NOT realizable by any nonnegative factorization `V = WH` and MUST NOT be promoted as-is.**
  - **Necessity proof (Astra 6.3):** Let `R_k = R_{1..k,*}` and `A = H̃ D_c^{-1/2}`. Since `D_r^{-1/2} W̃ M` has full column rank `k`, `row(A) = row(Z)`, so the orthogonal projector `R_kᵀ R_k` fixes `A` (`A R_kᵀ R_k = A`). Thus `X = H̃ Ψᵀ = A R_kᵀ` satisfies `X Xᵀ = A Aᵀ = H̃ D_c⁻¹ H̃ᵀ ≥ 0` entrywise, and symmetrically `Ωᵀ Ω = W̃ᵀ D_r⁻¹ W̃ ≥ 0` entrywise.
  - **Violation in `figure2-proposed.png`:** `x₁ = (1, 1.15, 0.25)` and `x₃ = (1, −1.14, 0.58)` give `x₁ x₃ᵀ = 1 − 1.311 + 0.145 = −0.166 < 0`, which cannot arise from any nonnegative `V = WH` despite satisfying `Ω M X = Σ₃`. (All other inner products are positive: `x₁ x₂ᵀ = 0.250`, `x₂ x₃ᵀ = 1.164`; `ω₁ᵀ ω₂ = 0.538`, `ω₁ᵀ ω₃ = 0.279`, `ω₂ᵀ ω₃ = 0.346`.)
  - **Sufficiency for `k = 3` & dot-moment constraint (Opus 5.5):** Under `Ω M X = Σ₃` with positive `M, Σ₃` and leading 1s, `X Xᵀ ≥ 0` and `Ωᵀ Ω ≥ 0` are also *sufficient* for `k = 3` (since `M X Xᵀ M` and `M Ωᵀ Ω M` are `3 × 3` doubly nonnegative, hence completely positive for `k ≤ 4`). Furthermore, the plotted clouds' **r**- and **c**-weighted means must sit at `0` with uncorrelated second moments `diag(σ₂², σ₃²)`.
  - **Unanimous remedy:** Drive Panels A, B, and C from **one purpose-built synthetic nonnegative rank-3 factorization** (`W, H` with unequal shares/arms so `σ₂ ≠ σ₃`, Y-shaped feature weights and spread-out sample weights so both triangles have comparable size on a shared isotropic scale). Corners, clouds, `M`, `Σ₃`, `X Xᵀ ≥ 0`, `Ωᵀ Ω ≥ 0`, and moments then agree by construction. Only Panel A's radial distances are exaggerated (`0 < r_i, c_j < 1`) and disclosed in the caption.

---

## 2. Where Agents Diverged & How They Resolved It

1. **Panel C triangles (`figure2-proposed.png` vs. realizable factorization):** Opus initially endorsed `figure2-proposed.png`; Astra proved the `X Xᵀ ≥ 0` violation (`−0.166 < 0`). Opus verified the proof, proved `k = 3` sufficiency, withdrew endorsement of `figure2-proposed.png`, and both converged on a single purpose-built synthetic nonnegative rank-3 factorization driving Panels A–C.
2. **Why `Z` is used (refining the Lead's review):** Opus flagged that the Lead's statement ("neither normalized matrix yields both planes via one ordinary SVD") was too strong in the noiseless case: SVD of `V_ss` gives the feature span from its row space, and scaling its column space by known `D_r` recovers the sample span too. Astra agreed. Both converged on stating what `Z` gives (**one symmetric SVD** giving unit first coordinates, diagonal vertex coupling `Ω M X = Σ_k`, and total-weighted squared error) without implying separate normalizations cannot recover noiseless planes.
3. **Ambient grey axes in Panels A & B:** Opus initially proposed keeping the 4 existing ambient axes with a `… n samples` cue; Astra proposed removing all ambient axes. After cross-examination (and a Round 2 crossover resolved in Round 3), **both unanimously converged on REMOVING ambient axes from A and B**, keeping origin `0`, the 3 component rays, translucent cone/slice, and explicit subtitles (`across n samples` / `across m features`), so coordinate axes appear cleanly for the first time in Panel C.
4. **Compact definitions (`Ψ, Φ, X, Ω`) in Panel C:** Astra initially moved them to the caption; Opus kept them. By Round 3 both converged on **keeping compact definitions in Panel C** ordered left-to-right (`Ψ` before `Φ`, `X` before `Ω`; Opus noted `X, Ω` may move to caption if space is tight).
5. **Panel E output heatmap colours (`Ŵ, Ĥ`):** Both caught the clash between orange features (`H̃` corners) / blue samples (`W̃` corners) in A–D and orange `Ŵ` / blue `Ĥ` in Fig. 1A & Panel E. After exploring neutral/`V`-palette heatmaps, **both unanimously converged on KEEPING orange `Ŵ` and blue `Ĥ`** for cross-figure continuity with Fig. 1A, paired with one explicit caption sentence: orange encodes features (feature points and feature-indexed matrix `W`), blue encodes samples (sample points and sample-indexed matrix `H`).
6. **Single remaining open choice for the user — Panel C corner-to-opposite-edge highlight (`x₁` ↔ **ω₂–ω₃**):**
   - **Astra 6.3 (Drop):** Move polarity illustration and derivation to Methods/supplement; the 5-panel main figure already tells a complete geometric story without adding a `σ₂, σ₃`-dependent relation.
   - **Opus 5.5 (Keep in neutral charcoal):** Use an outlined marker on `x₁`, solid charcoal edge on **ω₂–ω₃**, and 1-line note (`Corner x₁ fixes the line through the opposite edge ω₂–ω₃`), cutting it first if Panel C feels crowded—because it is the only element that *visually* shows the link rather than stating an equation.

---

## 3. Converged Blueprint for Panels A–E

- **Step 4 wording correction (both agreed):** In the noiseless model, Panel B *already* puts all points on flat `(k − 1)`-dimensional simplex planes. Panel C does not flatten them a second time—it supplies a shared `(k − 1)`-D coordinate system (`ψ₂..ψ_k`, `φ₂..φ_k`) to *read* both planes in `k − 1` coordinates (under noise, projection also projects points onto the estimated plane).
- **Panel A (~34–36 mm) — One scaled matrix contains two component cones:**
  - Center box: `Ṽ = D_a V D_b = W̃ M H̃`; `∑_{ij} Ṽ_{ij} = 1`; row sums **r**, column sums **c**; define `M` once as component shares of total **scaled** signal. Outward arrows `rows` (left) and `columns` (right).
  - Left/right headers: `Feature cone` (`each dot is a feature, measured across n samples`) and `Sample cone` (`each dot is a sample, measured across m features`); drop `H̃` / `W̃` from headers. Footers: `Dots: rows of Ṽ; Rays: rows of H̃` and `Dots: columns of Ṽ; Rays: columns of W̃`. Unbold row vectors `h̃₁, h̃₂, h̃₃`.
  - Geometry: Remove ambient grey axes; mark origin `0`; shade open cones with translucent multi-face orange/blue fill fading smoothly beyond the unit-sum tips (darker front face `0–h̃₁–h̃₂`, lighter back faces, lighter/dashed rear ray `h̃₃`/`w̃₃`); add a very faint dashed unfilled `sum = 1` triangle outline (keep only if it does not read as a closed cap at print size).
  - Dots: Representative subset (~40–60 dots) from the same synthetic factorization as B/C, **strictly closer to origin than the unit-sum tips (`0 < r_i, c_j < 1`)**, with exaggerated radial distances disclosed in caption and 1–3 faint outward radial arrows.
- **Panel B (~34–35 mm) — Normalization moves each cloud onto a simplex plane:**
  - Single vertical normalization arrows from A → B (`Row normalization: V_ss = D_r⁻¹ Ṽ` left; `Column normalization: V_fs = Ṽ D_c⁻¹` right). Delete the two duplicate horizontal boxes and the `—/ /—` symbol.
  - Center statement: `D_r V_ss = Ṽ = V_fs D_c`; `With unequal totals, generally not proportional, but linked by r and c`; `Same components, same shares M`.
  - Geometry: Same viewpoint/rays as Panel A (no ambient axes), **raise the lower edge of both tilted orange/blue planes clearly above origin `0`**.
- **Panel C (~52–55 mm) — One SVD of `Z` gives coordinates for both simplex planes:**
  - Short central vertical arrow from Panel B (`Ṽ`) into top box: `Z = D_r^{-1/2} Ṽ D_c^{-1/2} = Sᵀ Σ R` plus compact `Ψ = R_{1..k,*} D_c^{-1/2}; Φ = S_{1..k,*} D_r^{-1/2}`.
  - Vertical B → C arrows on the sides carrying `V_ss Ψᵀ` (left) and `Φ V_fs` (right), joined by lateral arrows `Ψ` (left) and `Φ` (right) out of the `Z` box.
  - Lower center box: `Ω M X = Φ Ṽ Ψᵀ = Σ_k` with `X = H̃ Ψᵀ; Ω = Φ W̃` (optional charcoal corner-to-edge line pending user decision).
  - Realizable coupled triangles + dots from the single synthetic factorization; keep `X` and `Ω` mini-tables unless they collide with the triangles.
- **Panel D (~50–53 mm):** Change footer `"Same link (Ω M X = Σ_k) holds for every positive scaling"` → `"The link Ω M X = Σ_k holds for every positive scaling"` (caption notes matrix values change across scalings).
- **Panel E (~18–21 mm):** Keep orange `Ŵ` and blue `Ĥ` matching Fig. 1A; add 1-sentence caption rule explaining colour encoding. Remove in-artwork `"Fig 2. ..."` title and replace generic `"Sans"` SVG font with Liberation Sans.

---

## 4. Required Corrections to `artifact/20261215_dual_simplex_duality_and_figure2.md` & Proposed House Rule

Corrections caught by the committee for `artifact/20261215_dual_simplex_duality_and_figure2.md` (and `figure/fig2/caption_notes_proposed.md`):
- **§3B line 85:** Absence of pure samples does not force a non-triangular convex hull (a smaller triangle is possible); say the observed hull *need not coincide with the latent triangle*.
- **§3B lines 87–89:** "No single matrix" is slightly too strong for disconnected support; say the prescribed scaled table *generally* lacks simultaneous constant row and column sums.
- **§3B line 88:** In `Z`, `√r_i` and `√c_j` are projections along the leading singular vectors (`√c` and `√r`), not ordinary row/column sums.
- **§3B line 89:** `Z` diagonally stretches axes, so its cones have *diagonally transformed rays*—not literally the same cones as `Ṽ`. Panel A depicts `Ṽ`.
- **§4 line 99 & `caption_notes_proposed.md`:** Document that the `figure2-proposed.png` pair (`x₁ x₃ᵀ = −0.166 < 0`) satisfies `Ω M X = Σ₃` algebraically but is not realizable by any nonnegative `V = WH`; do not promote it.

**Proposed house rule (GPT-6.3-Astra, 2026-12-15):**
> Before presenting schematic vertices as a realizable nonnegative model, verify their compatibility with nonnegative factors (`X Xᵀ ≥ 0`, `Ωᵀ Ω ≥ 0`) as well as the coupling equation; prefer vertices derived from one explicit nonnegative factorization.
