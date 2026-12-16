# Committee Consensus Response: Audit of Rendered CA Geometry SVGs (`fig0`–`fig4`), Generators, and Slide Text

- **Brief:** `artifact/handoff/20261216-0104_committee_ca_geometry_svgs_review.md`
- **Assets audited (read-only):** `figure/extra/ca_geometry/fig0_cone.{png,svg}` .. `fig4_weighted.{png,svg}`, `make_fig1_cone.py`, `make_figs_2_3_4.py`, `input_data.json`, `slide_text.md`, `package_commit.txt`
- **Members (read-only, no scripts/experiments/edits, converged in 1 round, both archived):**
  - Claude Opus 5.5 (`high`, profile `Advisor - Claude`, agent `70a80d48-3cf4-48de-a59e-506e5365f74a`)
  - Codex GPT-6.3-Astra (`high`, `Advisor - Codex` settings with user override `codex/gpt-6.3-astra`, agent `8783985b-26a0-4569-a207-04289eedbb90`)

---

## 1. Unanimous Verdict

**Approve with minor polish (converged in Round 1, zero disagreements).**

Both reviewers visually inspected all five 600-dpi PNGs and audited the generators, data, SVG markup, and `slide_text.md`. **No mathematical or geometric error was found in the drawings:**

- `OrthoCamera` is genuinely orthonormal (`right`, `up`, `view` mutually orthogonal unit vectors; `view · (1,1,1)/√3 > 0`, viewing the front face of both the unit and stretched simplices; depth layering and `Jointly` back-edge match). *(Note: `(W, H, J)` renders as a left-handed frame, which is harmless for labeled category axes.)*
- All 13 `housetasks` counts sum to 1,490; `r`, `c`, stretch factors (`1.58`, `1.98`, `1.71`), uniform `6.8×` cone scaling (`t ∈ [0.23, 0.74]`), exact Fig 1 → Fig 2 ray alignment, barycentric invariance (`fig2 → fig3`), and normal/center endpoints (`1/3`, `c`, `√c`) are all verified.
- All five SVGs share identical `100 × 80 mm` canvases, Inkscape layers, readable IDs, real Liberation Sans text with explicit `x`/`y` on `<text>` and `sodipodi:role="line"` tspans, and clean removal of hollow ray endpoints and `90°` markers.

---

## 2. Prioritized Polish Fixes (Both Reviewers Agreed)

### High-Priority Fixes Before Presenting
1. **Fix Euclidean-distance misstatement in speaker note (`slide_text.md:28`) [Both]:**
   - *"Tasks with more responses sit farther out from `(0, 0, 0)`"* is false across different rays (e.g., `Insurance` [138 counts] has smaller Euclidean norm `~0.063` than `Main meal` [133 counts, `~0.083`] before scaling).
   - **Fix:** Replace with *"Each task sits on its own ray, a fraction `6.8 · r_i` of the way from `(0, 0, 0)` to its profile on the triangle."*
2. **Fix white-stroke area bias on Figure 4 (`make_figs_2_3_4.py:385`, `slide_text.md:58–61`) [Both]:**
   - The fixed `0.32 pt` white SVG stroke covers the inner `0.056 mm` of every green disk, shifting visible green ratios from `1.80× / 3.24×` to `~1.89× / 3.56×`.
   - **Fix:** Use an external white halo (`paint-order:stroke fill`) or add `+0.056 mm` to drawn radii so visible green disk area matches `3.24×` faithfully.
3. **Fix Figure 2–4 leader near-misses and clips (`make_figs_2_3_4.py:284–285,305–306,428`) [Opus + Astra]:**
   - On `fig2`, the weighted-center leader touches the `Finances` dot (`0.78 mm` from center) and the plane-normal leader clears `Insurance` by `~0.2 mm` → nudge `p_norm_lbl` x from `53.0 → ~55.5` and `p_cent_lbl` x from `57.0 → ~52.1`.
   - On `fig2`–`fig4`, the `Holidays` leader terminates right next to the `(0, 0, 1)` vertex corner (`0.12 mm` away on `fig2`) → route more steeply from below directly to the `Holidays` dot.
   - On `fig2`, the `Laundry` leader clips the opening `(` of `(1, 0, 0)` → route cleanly below `(1, 0, 0)`.
4. **Lock vertex-label positions between Figure 1 and Figure 2 (`make_figs_2_3_4.py:278–280`) [Both]:**
   - Unit vertex labels currently shift by `0.1–0.4 mm` from `fig1 → fig2`. Match `make_fig1_cone.py:291–293` offsets identically: `(-2.2, +0.8)`, `(+0.6, -2.2)`, `(-1.5, +3.3)`.
5. **Prevent foreground purple axes from slicing through cone dots on Figures 0–1 (`make_fig1_cone.py:267–281,348–353`) [Astra]:**
   - Draw `Repairs` and `Laundry` (or cone dots) cleanly above the foreground axis strokes so the purple lines do not cut across those two dots.

### Code & Repository Hygiene (Both Reviewers)
- **Remove dead code in `make_figs_2_3_4.py`:** unused `COL_PURPLE_DARK` (line 41), `v_*` helpers (49–67), `svg_polyline` (70), `right_angle_marker_3d` (133), and unused `arr_green` `<marker>` in `fig3`/`fig4`.
- **Update stale 4-slide docstrings:** `make_fig1_cone.py:2–10` (add `fig0`), `make_figs_2_3_4.py:2`, `slide_text.md:6` ("5 figures / `fig0`–`fig4`").
- **Overwrite-guard note:** Add an explicit header warning to both generators not to rerun after manual Inkscape edits (per `AGENTS.md`: SVG becomes master after first hand edit).
- **Data provenance (`input_data.json:3`):** Cite the original `housetasks` dataset (not only the git-ignored `out/` scratch path).

### Optional High-Value Polish (User Discretion)
- **Keep `Insurance` labeled on `fig2`** at its `fig1` location so viewers keep tracking it as it lands on the simplex (Opus).
- **Stop green dashes slightly short of the purple arrowhead** on `fig3`–`fig4` so no stray green dash lands on the purple arrowhead (Opus).
- **Set `fig4` mean-task base radius to `0.78 mm`** (matching `fig3`, instead of `0.88 mm`) so average-mass tasks keep their `fig3` size rather than 10 of 13 dots growing (Opus).
- **Slightly larger slide text (`7 pt` labels, `8 pt` axis titles)** and slightly bolder guide rays on `fig1` for large seminar rooms (Opus + Astra).
- **LibreOffice import note (Opus):** Importing the **600-dpi PNGs** into LibreOffice avoids any risk of LibreOffice mis-rendering SVG `dy` subscript shifts or zero-width spaces (the SVGs remain ideal for Inkscape editing).
