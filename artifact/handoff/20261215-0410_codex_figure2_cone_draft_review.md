# Independent Pre-Delivery Review: 5-Panel Figure 2 Cone-to-Simplex Draft & Updated Duality Summary

- **Recipient:** Reviewer — `Advisor - Codex` (`codex/gpt-6.2-sol`, `high`, read-only).
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
- **Workspace ID:** `wks_f1fc0452fbbda285`
- **Role:** Read-only reviewer. Do NOT edit, create, or delete any files.

## Scope of Review

Verify the mathematics, code/invariants, visual rendering, and updated manuscript notes for the new separate 5-panel Figure 2 comparison draft (`figure/fig2/figure2-cone-draft.{svg,png,pdf}`) and the updated duality summary.

### Files to Inspect (Read-Only)
1. Generator script: `figure/fig2/make_fig2_cone_draft.py`
2. Saved synthetic data & invariants: `figure/fig2/cone_draft_data.json`
3. Rendered 600-dpi PNG & crops (open images directly!):
   - `figure/fig2/figure2-cone-draft.png`
   - `out/fig2_draft_review/new_AB.png`
   - `out/fig2_draft_review/new_C.png`
   - `out/fig2_draft_review/new_DE.png`
4. SVG & bounding-box audit: `figure/fig2/figure2-cone-draft.svg` and `out/fig2_draft_review/query_all.csv`
5. Caption notes:
   - `figure/fig2/caption_notes_cone_draft.md`
   - `figure/fig2/caption_notes_proposed.md` (updated defect warning)
6. Updated duality summary: `artifact/20261215_dual_simplex_duality_and_figure2.md` (§3B and §4)
7. Reference notation and committee consensus:
   - `README.md` (lines 90–115)
   - `artifact/handoff/20261215-0343_committee_figure2_cone_draft_response.md`
   - Confirm promoted master `figure/fig2/figure2.{svg,png,pdf}` was NOT modified (`git status`).

## Specific Checks Requested

1. **Mathematical & implementation audit of `make_fig2_cone_draft.py`:**
   - Independently verify the synthetic nonnegative rank-3 factorization (`seed = 20261215`, `m = 360`, `n = 240`), QR + Jacobi `3 × 3` SVD, sign orientation, and every reported invariant in `cone_draft_data.json` and `caption_notes_cone_draft.md` (including `∑ Ṽ = 1`, `Ṽ ≥ 0`, `M`, `Σ_3`, `σ₂ ≠ σ₃`, `Ω M X = Φ Ṽ Ψᵀ = Σ_3`, `X Xᵀ ≥ 0`, `Ωᵀ Ω ≥ 0`, weighted means & covariances = `diag(σ₂², σ₃²)`, and Panel A radial depths strictly `< 1`).
   - Check that Panel D uses the unchanged verified seed-1000 coordinates from `figure/fig2/panelC/coordinates.csv`.
   - Check that `make_fig2_cone_draft.py` follows `AGENTS.md` (no stopping/branching on illustrative properties, pure Python stdlib, `README.md` notation, Liberation Sans font, mm `viewBox`, readable ids, no modification to `figure2.svg`).
2. **Visual & layout audit of `figure2-cone-draft.png` (and crops):**
   - Inspect all 5 panels (A–E) directly in the PNGs: check for any overlapping labels, clipped arrows, axis collisions, typography/boldness errors (`h̃_t` and `x_t` regular weight; **w̃_t** and **ω_t** bold; **r**, **c** bold), floating plane clearance above origin `0` in Panel B, cone shading & `sum = 1` clarity in Panel A, coupled non-congruent triangles at shared isotropic scale without corner-to-edge highlight in Panel C, and exact match of Panels D & E.
3. **Accuracy & consistency of updated `.md` files:**
   - Audit every claim and number in `artifact/20261215_dual_simplex_duality_and_figure2.md` (§3B, §4), `figure/fig2/caption_notes_cone_draft.md`, and `figure/fig2/caption_notes_proposed.md` against `cone_draft_data.json`, `figure/fig2/panelC/package_commit.txt`, and `README.md`.
   - Verify `AGENTS.md` was NOT modified for the house rule.

## Required Output

Return:
- **Verdict:** Approve / Approve with minor fixes / Request changes.
- **Findings:** Numbered list with exact `file:line` references, separating blockers from minor nits.
- **Open questions** (if any).

Read-only review: do NOT edit, create, or delete any files.
