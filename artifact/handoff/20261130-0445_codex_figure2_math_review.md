# Review request: Figure 2 mathematics and figure text

Recipient: Codex (reviewer, read-only). Repository:
`/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
(workspace `wks_abf130d2b9ce4603`). Read `AGENTS.md` first.

## Task

Check that every formula and mathematical statement in the new Figure 2 is
correct under the notation of `README.md`, and that the figure text matches
the draft except for the listed corrections.

Inputs:

- Figure: `figure/fig2/figure2.svg` (open `figure/fig2/figure2.png`, 600 dpi),
  generator `figure/fig2/make_fig2.py`.
- User's draft (page 2): `out/20261130_fig2_check/draft_page2.png`.
- Math note with the corrections and derivations:
  `artifact/20261130_figure2_math_check.md`.
- Caption draft: `figure/fig2/caption_notes.md`.
- Check scripts: `out/20261130_fig2_check/identities.R` and `exponent.R`.
  `exponent.R` needs GeneralDualSimplex 0.44.0 from `/tmp/gdslib`
  (checkout `18a2f2151b6d3601e033c3d10f96765259b34394`).
- Package scaling code (read only):
  `/workspace/dual_simplex_functional/general_dual_simplex/R/dso-scaling.R`.

Questions:

1. Are panels A, C and D correct (indices, transposes, which matrix projects
   features versus samples, and the first row/column of ones in Ω and X)?
2. Is the panel E derivation right: C_ij = (row sum i)(column sum j) of V and
   exponents −1, −1/2, −1/2, 0 for Uniform, Expression, Landa, Homoskedastic?
   Is the exactness note true: exact for Expression and Homoskedastic, and
   exact for Uniform and Landa only when V has rank 1? Check against the
   package code, not only the note.
3. Is the draft's formula C ≈ c₀(Σ_p V_pj Σ_q V_iq)⁻¹ V_ij indeed inconsistent
   with the table, as the note claims?
4. Does any figure or caption statement claim more than the derivation
   supports?

Do not edit files. Reply with a verdict, findings (file and line or panel),
and open questions.
