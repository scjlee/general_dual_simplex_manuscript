# Review request: Figure 2E empirical trend and new E wording

Recipient: Codex (reviewer, read-only). Repository:
/workspace/dual_simplex_functional/general_dual_simplex_manuscript.
Workspace: wks_abf130d2b9ce4603 ("Figure 2"). Read AGENTS.md first.

The user asked (2026-12-01): change 2E to their draft (title Z_ij/V_ij ≈
κ(ρ_iγ_j)^p; ρ, γ row and column means of V; footnotes below), extract the code
of the right-hand "Empirical trend" plot from their Rmd
(/home/paseo/.paseo/uploads/upload_df711d1e-57e3-406c-b632-832bc523c362/261201_figure2.Rmd,
sections "load", "E", "Trend + point"), keep Figure 2's style, and add an inset
with the fitted equation. Data: /data/k3_simulation_balanced-population_with-pure_both-marginals_coord-optimization.rds
and /data/k3_simulation_balanced-population_Landa_homoskedastic-marginals.rds.

Uncommitted changes to review (`git diff` and `git status`):

- figure/fig2/panelE/empirical_trend.R (new) and its outputs binned.csv,
  trend.csv, package_commit.txt. Run log: out/20261201_fig2e/run2.log.
- figure/fig2/make_fig2.py: panel_e, trend_plot, and the switch of Figure 1A
  parsing from regex to ElementTree (Figure 1's SVG was reformatted by Inkscape;
  input_data.json is unchanged byte-for-byte in values).
- figure/fig2/figure2.svg/.pdf/.png, caption_notes.md, README.md,
  package_commit.txt.
- artifact/20261130_figure2_math_check.md, section "Fourth revision".
- artifact/decisions.md, last entry.

Please check:

1. empirical_trend.R reproduces the Rmd's computation (rho/gamma from the
   Uniform V, Z = GetData "biwhitened", merge by K, SEED, feature, sample, NA
   removal, 200 bins on log10(1/rg) shared across marginals, mean and 5/95%
   quantiles, OLS on log10). Any difference in results, not only in memory use.
   You may rerun it (about 5 min, ~20 GB RAM):
   `GDS_LIB=/tmp/gdslib Rscript figure/fig2/panelE/empirical_trend.R` — but it
   overwrites the outputs; if you rerun, write to a copy of the script with
   OUT changed to a directory under out/.
2. The plot in make_fig2.py draws what the CSVs say (axes, ticks, band, means,
   fit lines, inset κ and p = −slope, κ = 10^intercept).
3. Every statement in 2E and the caption draft: table targets (Uniform kept
   1/m, 1/n against the draft's 1/n, 1/m; Expression ρ_i/Σρ), exponents, the
   footnotes "§ Z reproduces the Sinkhorn scaling used in Figure 1", "‡ The SVD
   of Z is correspondence analysis of Ṽ with the trivial dimension kept", "†
   Z reproduces Landa's bi-whitening of Poisson data; l, h: leading singular
   vectors of this bi-whitened matrix". The figure follows the user's wording
   without "up to a constant"; say whether that is acceptable or misleading.
   Check the Landa (2022) Poisson bi-whitening claim against the primary source
   or the package documentation (package: /workspace/dual_simplex_functional/general_dual_simplex,
   read only; R/dso-scaling.R).
4. Numbers in caption_notes.md "Empirical trend" and the math note against
   trend.csv and the run log.
5. Render: open figure/fig2/figure2.png (panel E is at the bottom) and judge
   legibility; text 5–7 pt.

Do not edit tracked files. Return: verdict, findings with file:line, open
questions. Write the reply to this file's sibling with suffix _response.md.
