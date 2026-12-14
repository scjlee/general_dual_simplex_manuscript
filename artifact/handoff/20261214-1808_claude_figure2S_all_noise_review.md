# Review the full noise sweep in Figure 2S-C

Recipient Claude. Repository `general_dual_simplex_manuscript`.
Paseo workspace `wks_eae2eb8dafb28fa0`.

Read-only review. The user clarified that the rightmost ratio plot in 2S-C
should include every archived noise model. The two scree plots retain NB and
Normal. The ratio plot should retain the automatic y-range and include the
noiseless control plus Normal, Poisson, Mul (archived as Gamma) and NB, with
all four series in each condition. Inspect the extraction and plot changes
and the small saved panel inputs as soon as regenerated. The extraction log
is `/tmp/gds-fig2s-all-noise-extract.log`. The pre-change C inputs are saved
as `panelC-before.rds` in the directory named in
`/tmp/gds-fig2s-all-noise-work`. Avoid reading the large archives in
parallel with extraction. The lead handles layout and export checks.
Return a verdict with file and line for any findings.
