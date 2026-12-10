# Independent Review: Streamlined Proposed Figure 2 Revision

Recipient: Reviewer (`codex/gpt-6.2-sol`, high, `profile=Advisor - Codex`)
Repository: `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
Workspace ID: `wks_abf130d2b9ce4603`

## Context (read-only)

The user supplied a streamlined update (`/home/paseo/.paseo/uploads/upload_f0999988-4ed3-4048-87a6-e751b7f900ed/261210_figure2_draft.pdf`, rendered at `out/261210_figure2_draft_v2.png`) trimming text from our previous `figure2-proposed.svg` and requesting three additional changes:
1. Remove all vertex colors (monochrome vertices).
2. Make coordinate axes in Panel B cross near the center so they do not imply positive-only coordinates.
3. Remove the tracked point across Panels A–C.
4. Keep all previous mathematical, notation, and repository constraints satisfied.

Note: In Panel B of the user's PDF draft, there were hand-typed typos (`D_c^{-1/2} Ṽ D_c^{-1/2}`, swapped `Ψ = S D_c^{-1/2}; Φ = R D_c^{-1/2}`, `"Lined"`, `"One decomposition of V estimate"`), which were corrected to match `README.md` lines 108–114 (`Z = D_r^{-1/2} Ṽ D_c^{-1/2} = S^T Σ R`, `Φ = S_{1..k,*} D_r^{-1/2}`, `Ψ = R_{1..k,*} D_c^{-1/2}`, `Ω M X = Φ Ṽ Ψ^T = Σ_k`).

## Files to inspect (read-only)

1. `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/figure2-proposed.png`
2. `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/figure2-proposed.svg`
3. `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/make_fig2_proposed.py`
4. `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/caption_notes_proposed.md`
5. `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/README.md` (lines 90–115)
6. `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/out/261210_figure2_draft_v2.png` (user's streamlined draft)

## What to verify

1. **Mathematical & notation exactness:** Verify every formula, subscript, transpose, bolding rule, and claim in Panels A–D and `caption_notes_proposed.md` against `README.md` lines 90–115.
2. **User's 3 explicit requests + streamlining:** Confirm all vertex colors are removed, Panel B axes cross near the interior center cleanly without colliding with labels/insets/arrows, tracked dots are completely removed, and the text matches the user's leaner scope.
3. **Data & protected-file fidelity:** Confirm Panel C matches `figure/fig2/panelC/coordinates.csv` (`516d87a3cce239d3acfdb87a6098f8fe5f0fc492`) and that active `figure/fig2/figure2.{svg,png,pdf}`, `make_fig2.py`, `caption_notes.md`, and `panelC/` are untouched.
4. **Visual / SVG quality:** Inspect `figure2-proposed.png` and SVG bounds for any overlaps, clipping, or legibility issues.

Return a concise **Verdict** (approve / approve with minor revisions / revise), **Findings** (with file + line/ID), and **Open questions**.

Read-only review. Do NOT edit, create, or delete any files, and do NOT run simulations or experiments.
