# Handoff: Promote Figure 2 proposed & create committee comparison draft

- **Recipient:** Implementer (`antigravity/gemini-4-hydrogen`, `high` thinking — user override of `Implementer` profile's `xhigh`)
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
- **Workspace ID:** `wks_f1fc0452fbbda285`
- **Date (UTC):** 2026-12-15 02:08

## Context and hard constraints

- **Preserve the user's hand edit:** Commit `7fb56d6` ("Split figure 2A box title") hand-edited `figure/fig2/figure2-proposed.svg` in Inkscape (and updated `figure/fig2/figure2-proposed.png`, but not `figure2-proposed.pdf`). Do NOT overwrite that hand-edited SVG by regenerating from `make_fig2_proposed.py`! Treat `figure/fig2/figure2-proposed.svg` as the master Inkscape SVG.
- **Do NOT delete any tracked files** and **do NOT commit or push**. Leave the workspace ready for the user to compare the promoted main Figure 2 (`figure/fig2/figure2.png`) against the separate comparison draft (`figure/fig2/figure2-proposed.png`).
- **Verify every SVG edit:** export 600 dpi PNG and vector PDF via Inkscape, run `inkscape --query-all` to check every text element stays inside the canvas and has zero box/label collisions, and **open both rendered PNGs** to inspect visually before reporting done.

## Task 1: Promote current `figure2-proposed` to main Figure 2

1. Back up the current pre-promotion main files into `out/figure2-pre-promotion-20261215/` (untracked scratch directory): `figure2.{svg,png,pdf}`, `make_fig2.py`, `caption_notes.md`, and `panelC/`.
2. Copy the hand-edited `figure/fig2/figure2-proposed.svg` → `figure/fig2/figure2.svg` (preserving the user's split Panel 2A title and Inkscape edits; update only the root `<svg id>`/`<title>` if helpful, or keep intact).
3. Export `figure/fig2/figure2.png` (600 dpi) and `figure/fig2/figure2.pdf` directly from `figure/fig2/figure2.svg` using Inkscape so SVG, PNG, and PDF match 100%.
4. Sync `figure/fig2/panelC_proposed/` (`coordinates.csv`, `marginals.csv`, `package_commit.txt`, `project.R`) into `figure/fig2/panelC/` (updating any internal `panelC_proposed` path reference inside `figure/fig2/panelC/project.R` to `panelC`). Keep `panelC_proposed/` intact (tracked).
5. Copy `figure/fig2/make_fig2_proposed.py` → `figure/fig2/make_fig2.py` (updating default paths `panelC_proposed` → `panelC` and `figure2-proposed.svg` → `figure2.svg` so the generator matches the promoted layout, while noting `figure2.svg` is now the hand-edited Inkscape master).
6. Update `figure/fig2/caption_notes.md` from `figure/fig2/caption_notes_proposed.md` (removing the "proposed revision" preamble while keeping the exact draft caption and provenance, updated to `panelC/`).

## Task 2: Apply the committee's proposed revisions to a separate comparison draft

Start from the promoted hand-edited Inkscape master (`figure/fig2/figure2.svg`) and write the revised comparison draft to `figure/fig2/figure2-proposed.svg` (plus 600 dpi `figure/fig2/figure2-proposed.png`, vector `figure/fig2/figure2-proposed.pdf`, and updated `figure/fig2/caption_notes_proposed.md`), so the user can directly compare `figure/fig2/figure2.png` (promoted main) vs. `figure/fig2/figure2-proposed.png` (committee draft). Keep all Inkscape edits (including the user's split Panel 2A title) and Panels C and D completely intact!

Apply these two targeted, surgical edits to `figure/fig2/figure2-proposed.svg`:

1. **Panel 2A — make the shared-component link visible:**
   - Add one clean, compact centered line below the Panel 2A center box / between the two normalization arrows (in the open band around `x = 90 mm`, clearing the arrows, text, and both 3D simplices with comfortable margin):
     `Same components, same weights M` (Liberation Sans, ~5.5–6 pt, readable `#333333` or `#1a1a1a`, bold or semi-emphasized, matching existing Panel 2A styling).
   - Update `figure/fig2/caption_notes_proposed.md` Panel A caption by appending:
     `For a given scaling, the two simplices share the same components and the same component weights M. The two normalized matrices differ by known row and column totals, V_ss,ij = (c_j / r_i) V_fs,ij; uniform totals make this factor constant (m/n), so the matrices are proportional, as in Kleverov et al.`

2. **Panel 2B — replace the incompatible identical schematic triangles with a genuinely coupled, non-identical pair satisfying `Ω M X = Σ_k`:**
   - Currently, Panel 2B draws identical corner coordinates `(18.1, 4.08), (-9.6, -12.8), (-10.4, 12.8)` relative to the axis crossing on both sides (`make_fig2_proposed.py:275–278`), which cannot satisfy `Ω M X = Σ_3` for any positive `σ_2, σ_3` and wrongly implies congruent triangles.
   - Construct an exact mathematical $k = 3$ coupled pair `(X, M, Ω, Σ_3)`:
     - Pick clearly non-equal positive component masses `M = diag(μ_1, μ_2, μ_3)` summing to 1 (e.g., around `(0.42, 0.33, 0.25)` or similar) and descending singular values `1 > σ_2 > σ_3 > 0` (e.g., `σ_2 ≈ 0.65, σ_3 ≈ 0.45`, tuned so both triangles fit comfortably inside their `37.5 × 32.0 mm` Panel 2B tinted planes with clean room for vertex labels `x_1..x_3`, `ω_1..ω_3`, centered axes `ψ_2, ψ_3` / `φ_2, φ_3`, and the `X` and `Ω` inset matrices!).
     - Choose 3 feature corners `X` (first column `1`, satisfying `μ^T X = [1, 0, 0]`) so that the feature triangle looks clearly non-equilateral and balanced inside the left box.
     - Compute `Ω = Σ_3 X^{-1} M^{-1}` **exactly**.
     - Verify numerically in Python (and print in your report!):
       - `max |Ω M X - Σ_3| < 1e-12`
       - `max |Ω[0, :] - 1| < 1e-12` and `max |X[:, 0] - 1| < 1e-12`
       - `max |X Σ_3^{-1} Ω - M^{-1}| < 1e-12` (so every off-diagonal pair `s ≠ t` satisfies `x_{t,2} ω_{2,s} / σ_2 + x_{t,3} ω_{3,s} / σ_3 = -1`)
       - `σ_1 = 1 > σ_2 > σ_3 > 0`, `μ_t > 0`, `sum(μ) = 1`
       - Both triangles are **visibly non-congruent / differently shaped**, and use **the exact same isotropic mm-per-unit scale** on axes 2 and 3 within each plot (and ideally across both plots!) with mathematical y pointing UP (SVG y = `cy - scale * v`) and origin `(cx, cy)` strictly inside both triangles!
   - Update ONLY the Panel 2B schematic triangle paths, interior dots (using the existing `feature_bary` and `sample_bary` weights from `figure/fig2/input_data.json` combined with the new coupled vertices!), axis crossing positions (keeping `ψ_2, ψ_3` and `φ_2, φ_3` tips and labels clean), vertex labels (`x_1..x_3`, `ω_1..ω_3`), and reposition the `X` and `Ω` inset matrices slightly ONLY if needed to avoid any collision.
   - **Subtle duality highlight (clean, non-cluttering):** Highlight corner `x_1` (e.g. a small filled orange/vermilion marker circle `r ≈ 0.85 mm` on corner `x_1`, matching the Figure 2 warm accent `#d55e00`) and its coupled opposite edge connecting `ω_2` and `ω_3` on the sample triangle (a crisp solid `#d55e00` stroke over that one dashed edge, ~0.5 pt), so a geometric reader immediately sees one corner-to-opposite-edge pair! Keep the other two edges dashed `#1a1a1a` and explain the highlight in one sentence in `figure/fig2/caption_notes_proposed.md` Panel B caption (noting also that Panel B's illustrative triangles satisfy `Ω M X = Σ_3` with the printed `μ` and `σ` values, while emphasizing they are illustrative).
   - Keep `figure/fig2/make_fig2_proposed.py` updated to match the mathematical parameters (or put the surgical SVG updater script in `out/figure2-committee-draft/update_draft.py`) — wait: put the surgical XML updater script in `out/figure2-committee-draft/update_draft.py` so `figure2-proposed.svg` preserves every Inkscape hand edit!

## Verification checklist (return in final message)

1. Confirm all backup paths (`out/figure2-pre-promotion-20261215/`) and exact list of modified files.
2. Report the exact coupled Panel 2B parameters (`M`, `Σ_3`, `X`, `Ω`, mm-per-unit scale) and numerical verification residuals (`max |Ω M X - Σ_3|`, off-diagonal `x_t Σ^{-1} ω_s` check = `-1`).
3. Report Inkscape 600 dpi export + `inkscape --query-all` bounds check (confirm zero text outside canvas and zero overlaps in Panels 2A and 2B) for BOTH `figure/fig2/figure2.svg` and `figure/fig2/figure2-proposed.svg`.
4. Confirm you visually opened and inspected BOTH `figure/fig2/figure2.png` and `figure/fig2/figure2-proposed.png`, noting any visual differences or remaining nits.
5. Confirm `git status` shows no deleted tracked files and no commits were made.
