# Review nominal SNR in Figures 1 and 3

Claude reviewer, repository `general_dual_simplex_manuscript`, Paseo workspace
`wks_eae2eb8dafb28fa0`. Review the working tree read-only.

The user confirmed that the figures should display the reciprocal of the
archived target noise-to-signal variance ratio. Check that the Figure 1 and 3
SVGs and their plot generators consistently show nominal SNR ∞ for the
noiseless control and 10⁴, 10³, 10², 10¹, and 10⁰ for the perturbed
conditions. Check that conditions keep their order and that values and
captions agree. Figure 1D standalone SVGs are untracked but in scope.
The uploaded originals under `reference/` are historical.

For the calibration definition see package `R/simulation.R`, `FindGridPoint`,
at 0.47.0 commits `43ce1b89a9ae1005db2f5f5bd376feecb0ec0e89` and
`337174d007a9205e0fc6368ead65c7e265eae340`. The original SVGs have numbered
backups under `/tmp/gds-snr-7JrO8i/figure/`. The editor is refreshing exports
and checking the renders separately. Return a verdict and file/line findings.
