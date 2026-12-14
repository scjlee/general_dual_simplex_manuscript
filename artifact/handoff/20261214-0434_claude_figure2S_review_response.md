# Claude review of Supplementary Figure 2S

**Verdict:** Approve the data path with caption changes. The archive selection, the reductions, the mapping to panels and the Figure 3B label removal are correct. However, the caption draft leaves out two things the archive shows about QVF, and these change how Panels A and C read.

## What I verified

- **Archive selection:** the extraction log shows only Homoskedastic and QVF, with 42 conditions × 20 seeds = 840 runs. Panel D has 420 values per metric, side and scaling (21 conditions × 20 seeds).
- **SNR labels:** `FindGridPoint` defines `noise_level` as the "target noise-to-total-signal variance ratio" (`<package>/R/simulation.R`). So 1/10 maps to nominal SNR 10¹. The Panel B noise share of about 9.2% at that level is consistent with this.
- **Spectral normalization:** Homoskedastic scaling gives Z = Y/s (`<package>/R/dso-scaling.R:121–135`). In `figure/fig2S/panelC/input_data.rds`, Raw and Homoskedastic spectra agree to a relative difference of 3.0e-13. Noisy σ₄/σ₃ ratios agree to 2.9e-14. This confirms that the Raw formula at `figure/fig3/extract_data.R:62–65` matches the Z normalization at lines 52–56.
- **RMSE mapping:** D uses `oracle_rmse` (error left by the projection step) and E uses `rmse` (error over all entries of the deconvolution). This matches `<package>/R/benchmark.R:27–36`.
- **No Figure 3 regression:** without `--supplement`, the generators behave as before. Raw comes from all Expression runs, Before from Uniform runs, and no ratio filter applies.
- **Label removal:** `source-noise-level` no longer appears in `figure3.svg`. In 2S, `initialize()` no longer creates it.
- **Provenance:** the build commit `337174d007a9205e0fc6368ead65c7e265eae340` is an ancestor of the checkout `43ce1b89a9ae1005db2f5f5bd376feecb0ec0e89`, and `R` and `src` do not differ between them.

## Findings

1. **The noiseless QVF control is actually expression scaling** (`figure/fig2S/README.md:10–23`).
   - I read `state$scaling$params$qvf$beta` from the archive: all 20 noiseless QVF runs have β = NA, so they fell back to expression marginals. The package documents this fallback.
   - The ∅ QVF bar in Panel A (scaled) matches Before exactly (97.22990002%), which is consistent with that.
   - So the ∅ QVF values in A, the C ratio plot, D and E are not QVF scaling. The caption should say so.

2. **For NB and Normal, QVF selected β = 0, which is plain Landa Poisson bi-whitening** (`figure/fig2S/README.md:18`).
   - Every NB and Normal QVF run selected β = 0, except NB at SNR 10⁰ (median 0.05, maximum 0.05). Poisson also selected β = 0.
   - Only Gamma selected a quadratic fit (β from 0.95 to 1.00).
   - So the two noise models chosen for Panel C are the ones where QVF reduces to Landa. One consistent explanation is that the variance function has zero intercept, so it cannot represent constant-variance Normal noise. This is from the package documentation and was not tested separately.
   - The caption should report the selected β. The choice between Normal and Gamma for C also bears on the scientific claim (see the first question below).

3. **Before and Homoskedastic are identical in A (standardized) and in B** (`figure/fig2S/README.md:10–17`).
   - The values match exactly because Z = Y/s; for example, the NB Noise totals are 9.180708 in both.
   - The caption explains the overlap only for the C scree curves. Readers may take the duplicated facets for an error, so the caption should state the identity once.

4. **Nit: noise models appear in a different order in C.** The scree plots show NB then Normal, but the ratio facets show ∅, Normal, NB. Figure 3 has the same pattern.

## Open questions for the user

- Should Panel C show Gamma instead of Normal? Gamma is the only noise model where QVF differs from Landa.
- Should the noiseless QVF control stay in Panel C, labelled as expression scaling, or be dropped?
- Should the Before facets in A (standardized) and B, and the Raw curve in C, stay, given that they duplicate Homoskedastic?

## Limits

I did not edit, create or delete any repository files; `figure/fig2S/` is untracked work by the lead. The β table came from one read-only pass over the archive, run after extraction had finished, with output to the terminal only. I did not check the 600 dpi artwork or the Inkscape bounds. One possible issue I did not test is inherited from Figure 3: the expression bins pool ranks over all runs (`extract_data.R:87`), and tied ranks at a bin boundary could be split between bins.
