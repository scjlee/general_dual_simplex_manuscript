# Review request: Figure 2E footnote § (Uniform = Figure 1 Sinkhorn)

Recipient: Codex (reviewer, read-only). Repository:
`/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
(workspace `wks_abf130d2b9ce4603`). Read `AGENTS.md` first.

Check one new claim. Panel E footnote: "§ Ṽ reproduces the Sinkhorn scaling
used in Figure 1, up to a constant." Same sentence in
`figure/fig2/caption_notes.md`. Evidence: `artifact/20261130_figure2_math_check.md`,
last paragraph ("Uniform"); script `out/20261130_fig2_check/uniform_sinkhorn.R`
(GeneralDualSimplex 0.44.0 from `/tmp/gdslib`; legacy DualSimplex in renv).
Figure 1 scaling: `figure/fig1/README.md` ("Full Figure 1g") and
`figure/fig1/caption_notes.md`. Render: `figure/fig2/figure2.png`.

Questions: Is the claim accurate for what Figure 1 actually ran? Is
"up to a constant" the right qualifier? Any wording or layout problem in E?

Do not edit files. Reply with a verdict, findings with file and line, and open
questions.
