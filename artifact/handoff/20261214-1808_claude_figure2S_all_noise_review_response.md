# Claude review of the full noise sweep in Figure 2S-C

**Verdict: approve.** The extraction and plot changes do what the handoff asks, and the regenerated inputs are correct. I have one caption gap for the lead to raise with the user, plus two small notes. I made no repository edits.

**What I checked**

- **Code change:** `figure/fig3/extract_data.R:55` and the deleted filter at the old line 163 drop the supplement-only noise filter. In main mode the old condition already reduced to `MARGINAL == raw_marginal`, so Figure 3 extraction is unchanged. In `figure/fig3/render_plots.R:136` the removed block ran only in supplement mode, so Figure 3 rendering is also unchanged. The fixed y-limits at `render_plots.R:139–141` still apply only to Figure 3, so 2S-C keeps the automatic y-range.
- **Extraction run:** the log has no errors or warnings. It reports 840 runs from `_homo_QVF.rds` and 420 from the main archive, and the Expression/Homoskedastic match check passed. The supplementary archive has all five noise models: 6 levels × 20 seeds for each noise model, 1 level for the control.
- **Unchanged files:** panels A, B and D `input_data.rds` and all four `package_commit.txt` files are byte-identical to HEAD. Only `panelC/input_data.rds` changed. The saved `panelC-before.rds` is byte-identical to the HEAD version.
- **Panel C inputs:**
  - The spectrum is `identical()` to before, so the two scree plots won't change.
  - The ratios grew from 880 to 1,680 rows and contain no missing values.
  - Every combination of noise model, level and scaling has exactly 20 seeds, so all four series appear in every condition.
  - The old rows (∅, NB, Normal) are unchanged (maximum absolute difference 0).
  - Noise order is ∅, Normal, Poisson, Gamma (shown as "Mul"), NB, so no facet is empty.
- **Values:** the largest ratio rises from 0.309 to 0.329, from Mul under Raw and Homoskedastic. As before, Raw equals Homoskedastic in every noise model, and QVF equals Expression in the noiseless control (the fallback). The control values are about 10⁻¹⁵, as before.

**Findings**

1. **Caption gap (minor), `figure/fig2S/README.md:30–31`.** The β note covers only NB and Normal, but panel C now shows QVF for Poisson and Mul too. I read `result$state$scaling$params$qvf$beta` from `/data/k3_simulation_balanced-population_homo_QVF.rds`, whose checksum is recorded in `panelC/package_commit.txt`:
   - Poisson: β = 0 in all 100 runs.
   - Mul: β = 1 in 90 runs and 0.95 in 10, at every level.

   This is the one series where QVF visibly differs from Expression. Their median ratios are 0.0077 for QVF and 0.0132 for Expression, so without the β values a reader may be puzzled. Extending the sentence changes what the caption claims, so the user should decide. The same gap already existed for panels D and E.
2. **Facet order (note), `render_plots.R:136`.** The ratio facets used to run ∅, NB, Normal, matching the scree plots from left to right. They now run ∅, Normal, Poisson, Mul, NB, which matches panels A, B, D and E and Figure 3. I think that is the better order, but it no longer matches the scree plots beside it.
3. **Layout (for the lead's checks).** The ratio slot in `plot-slots.csv` is still 81 mm wide, but it now holds 21 SNR groups of four boxes each, up from 11. Check that the boxes and angled tick labels stay readable.

**Open question for the user:** should the 2S caption give the β values for Poisson and Mul in panel C?
