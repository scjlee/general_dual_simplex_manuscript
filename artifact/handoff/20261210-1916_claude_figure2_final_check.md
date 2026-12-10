# Independent Final Check: Proposed Figure 2 (Pre-Commit)

Recipient: Reviewer (`claude/claude-opus-5-5`, high, `profile=Advisor - Claude`)
Repository: `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
Workspace ID: `wks_abf130d2b9ce4603`

## Context (read-only)

Following Codex's approval of the streamlined proposed Figure 2 (`artifact/handoff/20261210-1909_codex_figure2_streamlined_review_response.md`), three final user-requested edits were applied:
1. Removed the vertex circle markers in Panel C (dashed triangles still join the three projected pure observations).
2. Removed the in-figure title (`layer_title`), shifting Panels A–D cleanly to `180 × 173 mm`.
3. Restored the Sinkhorn–Knopp hook at the top of Panel C (`V + feasible (r, c)` → `Sinkhorn–Knopp algorithm / Find D_a and D_b` → `D_a V D_b = Ṽ with row sums r and column sums c`), and updated `caption_notes_proposed.md` accordingly.

## Files to inspect (read-only)

1. `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/figure2-proposed.png`
2. `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/figure2-proposed.svg`
3. `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/make_fig2_proposed.py`
4. `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/caption_notes_proposed.md`
5. `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/README.md` (lines 90–115)

## What to verify

1. Exact math/notation consistency of the restored Panel C Sinkhorn–Knopp hook (`C_scaling_*`) and all Panels A–D + `caption_notes_proposed.md` against `README.md`.
2. Visual inspection of `figure2-proposed.png`: confirm no title, no vertex circles in Panel C, centered Panel B axes, monochrome vertices, zero tracked dots, and zero text overflows/overlaps.
3. Confirm active `figure/fig2/figure2.{svg,png,pdf}`, `make_fig2.py`, `caption_notes.md`, and `panelC/` are untouched.

Return a concise **Verdict** (approve / approve with minor revisions / revise) and **Findings** (file + line/ID).

Read-only review. Do NOT edit, create, or delete any files, and do NOT run simulations or experiments.
