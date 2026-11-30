# Review request: Figure 2 alternative panels C and E

Recipient: Codex (reviewer, read-only). Repository:
`/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
(workspace `wks_abf130d2b9ce4603`). Read `AGENTS.md` first.

## Task

Check the mathematics and the figure text of the alternative panels C and E.
Panels A, B and D are unchanged from `figure/fig2/figure2.svg`, which an
earlier review covered; do not re-review them.

Inputs:

- Figure: `figure/fig2/alternative/figure2-alt.svg` (open
  `figure2-alt.png`, 600 dpi). Generator: `figure/fig2/alternative/make_fig2_alt.py`.
- Claims: `artifact/20261130_figure2_math_check.md`, sections "E: derivation"
  and "Alternative C and E". Notes: `figure/fig2/alternative/README.md`.
- Check script: `out/20261130_fig2_check/exponent.R`. It needs
  GeneralDualSimplex 0.44.0 from `/tmp/gdslib` (checkout
  `18a2f2151b6d3601e033c3d10f96765259b34394`).
- Package scaling code (read only):
  `/workspace/dual_simplex_functional/general_dual_simplex/R/dso-scaling.R`.

Questions:

1. C: are the block structure and labels right? Check Sᵀ (m × n) with first
   column √a, R (n × n) with first row (√b)ᵀ, σ₁ = 1, σ = 0 for components
   k+1..n without noise, and Φ (k × m) and Ψ (k × n) with first rows of ones.
   Is "constant coordinate, dropped in D" accurate?
2. E: are α = 0, 1, 1, 2 and p = α/2 − 1 right for Uniform, Expression, Landa
   and Homoskedastic, for both row and column marginals?
3. Is the footnote exactly right? It reads: "Exact for every V: α for Uniform
   and Expression; p for Expression and Homoskedastic. The others hold exactly
   when V has rank one."
4. Is the sketch honest? It shows straight lines of slope p that cross, and
   κ only shifts a line vertically.
5. Is any statement stronger than the derivation supports? Check the notation
   too (λ, λ′, κ, R_i, K_j, C_ij).

Do not edit files. Reply with a verdict, findings (file and line or panel),
and open questions.
