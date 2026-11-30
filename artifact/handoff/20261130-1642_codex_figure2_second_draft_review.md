# Review request: Figure 2, second draft (new A, B and E)

Recipient: Codex (reviewer, read-only). Repository:
`/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
(workspace `wks_abf130d2b9ce4603`). Read `AGENTS.md` first.

## Task

Check the mathematics and figure text that changed in panels A, B and E.
C and D were reviewed before; only C's arrow label changed ("1..k components").

Inputs:

- Figure: `figure/fig2/figure2.svg` (open `figure2.png`, 600 dpi); generator
  `figure/fig2/make_fig2.py` (functions `panel_a`, `panel_b`, `panel_e`).
- User's draft: `out/20261130_fig2_check/draft2_page1.png`.
- Claims and corrections: `artifact/20261130_figure2_math_check.md`, section
  "Second draft".
- Package code (read only):
  `/workspace/dual_simplex_functional/general_dual_simplex/R/dso-scaling.R`
  (GeneralDualSimplex 0.44.0, `18a2f2151b6d3601e033c3d10f96765259b34394`).

Questions:

1. B: are the five key properties correct, including a = Ṽ1_n = W̃μ and
   b = Ṽᵀ1_m = H̃ᵀμ with μ the diagonal of M? Is "Find scaling matrices D_r,
   D_c (Sinkhorn algorithm)" accurate for B's prescribed-marginal example?
2. E: are the a, b entries right for Uniform, Expression and Landa as
   implemented? Are the two footnotes (‡, †) accurate? Is the exactness note
   right now that Homoskedastic is gone?
3. Does any statement contradict another panel? For example, B says Sinkhorn
   while ‡ says Expression needs no Sinkhorn iterations.

Do not edit files. Reply with a verdict, findings (file and line or panel),
and open questions.
