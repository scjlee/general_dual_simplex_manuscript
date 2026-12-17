# Review request: simplified Panel 3E presentation PNG

- **Recipient:** Claude (Reviewer, read-only)
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
- **Workspace ID:** `wks_3c8b7896708dce2e`
- **Role:** Reviewer (read-only; do not edit or create files in the repository).

## User request

Render a simplified Panel 3E for a work-in-progress presentation:

1. Use only pure signal (`NOISE == "none"`) and NB noise (`NOISE == "NB"`).
2. Use only uniform and expression marginals (`MARGINAL %in% c("Uniform", "Expression")`), labeled `"Sinkhorn"` and `"CA"`.
3. Output only `.png` under `figure/extra` (`figure/extra/panel3E_simplified.png`).

## Files to inspect

1. Generator script: `/home/paseo/.gemini/antigravity-cli/brain/e6219148-f4b6-435d-a1b9-bc87a933d53d/scratch/render_panel3E_simplified.R`
2. Source data and Figure 3 Panel E reference:
   - `figure/fig3/panelD/input_data.rds`
   - `figure/fig3/panelD/package_commit.txt`
   - `figure/fig3/render_plots.R` (lines 120–174)
   - `figure/fig3/figure3.png`
3. Output PNG: `figure/extra/panel3E_simplified.png`

## Checks requested

1. **Data fidelity:** Confirm the filtered dataset uses `metric == "rmse"` (Panel 3E deconvolution error, not `oracle_rmse`), retains all 20 seeds per condition (480 rows total), maps `Uniform -> Sinkhorn` (`#D55E00`) and `Expression -> CA` (`#009E73`) without swapping, preserves `NOISE_LEVEL -> SNR` order (`0 -> ∞`, `1/10000 -> 10⁴`, ..., `1 -> 10⁰`), and does not distort y-axis scaling or drop outliers (`outlier.shape = NA` while plotting all 20 seed points).
2. **Visual & slide quality:** Open `figure/extra/panel3E_simplified.png` and inspect strip labels (`Pure\nsignal`, `NB noise`), axis labels (`RMSE (×10⁻⁴)` for `W`, `RMSE` for `H`), horizontal SNR ticks, boxplot/point alignment, and bottom legend consistency with plotted boxplots.
3. Return a verdict (`APPROVE` / `REVISE`), findings with file and line references, and any open questions.
