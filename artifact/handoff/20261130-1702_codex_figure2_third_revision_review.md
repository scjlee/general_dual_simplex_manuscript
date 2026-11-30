# Review request: Figure 2 third revision (B properties, E footnotes)

Recipient: Codex (reviewer, read-only). Repository:
`/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
(workspace `wks_abf130d2b9ce4603`). Read `AGENTS.md` first.

## Task

Check the mathematics and figure text changed in this revision. Layout-only
changes (A label position, B bar length, B box size) need no review.

Inputs:

- Figure: `figure/fig2/figure2.svg` (open `figure2.png`, 600 dpi), generator
  `figure/fig2/make_fig2.py` (`panel_b` key properties, `panel_e` notes).
  `git diff figure/fig2/make_fig2.py` shows this round plus the uncommitted
  second draft (already reviewed in
  `artifact/handoff/20261130-1642_codex_figure2_second_draft_review.md`).
- Claims: `artifact/20261130_figure2_math_check.md`, section "Third revision".
- Caption draft: `figure/fig2/caption_notes.md`.
- Check script: `out/20261130_fig2_check/ca_landa.R` (needs GeneralDualSimplex
  0.44.0 from `/tmp/gdslib`, package checkout 18a2f2151b6d3601e033c3d10f96765259b34394).
- Package code (read only): `/workspace/dual_simplex_functional/general_dual_simplex/R/dso-scaling.R`.

Questions:

1. B: are the four properties right and sufficient as written
   ("a = Ṽ1_n, b = Ṽᵀ1_m"; columns of W̃ sum to 1; rows of H̃ sum to 1;
   "Diagonal of M sums to 1")?
2. E ‡: "Ṽ = V/T, no Sinkhorn iterations. The SVD of Z is correspondence
   analysis of Ṽ with the trivial dimension kept." Accurate? Any condition
   missing (e.g. connected support for the trivial triplet to be leading)?
3. E †: "Z reproduces Landa's bi-whitening D_u^{1/2} V D_v^{1/2} up to a
   constant, where D_u V D_v has uniform marginals; l, h: its leading singular
   vectors." Accurate against Landa, Zhang and Kluger (2022) and the package?
4. Is any statement stronger than the derivation supports? Is the caption
   draft consistent with the figure?

Do not edit files. Reply with a verdict, findings (file and line or panel),
and open questions.
