# Review request: simplified Panel 3E presentation PNG (SNR 100–1 update)

- **Recipient:** Claude (Reviewer, read-only)
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
- **Workspace ID:** `wks_3c8b7896708dce2e`
- **Role:** Reviewer (read-only; do not edit or create files in the repository).

## User request (updated)

Simplified Panel 3E for presentation slides (`figure/extra/panel3E_simplified.png`, PNG only):

1. Pure signal (`NOISE == "none"`, `NOISE_LEVEL == "0"`, labeled `"∞"`) and NB noise (`NOISE == "NB"`).
2. NB noise restricted to SNR `10²` to `10⁰` (`NOISE_LEVEL %in% c("1/100", "1/10", "1")`), labeled `"100"`, `"10"`, `"1"`.
3. Only `Uniform` and `Expression` marginals, labeled `"Sinkhorn"` and `"CA"`.

## Files to inspect

1. Generator script: `/home/paseo/.gemini/antigravity-cli/brain/e6219148-f4b6-435d-a1b9-bc87a933d53d/scratch/render_panel3E_simplified.R`
2. Source data and reference:
   - `figure/fig3/panelD/input_data.rds`
   - `figure/fig3/render_plots.R` (lines 120–174)
3. Output PNG: `figure/extra/panel3E_simplified.png`

## Checks requested

1. **Data fidelity:** Confirm `metric == "rmse"`, exact 320 rows (2 sides × 2 marginals × 4 SNR levels × 20 seeds), exact SNR mapping (`"0" -> "∞"`, `"1/100" -> "100"`, `"1/10" -> "10"`, `"1" -> "1"`), exact marginal mapping (`"Uniform" -> "Sinkhorn"` `#D55E00`, `"Expression" -> "CA"` `#009E73`), and unaltered linear y-axes with all seed points shown.
2. **Visual check:** Open `figure/extra/panel3E_simplified.png` and verify strip padding (`Pure signal` and `NB noise`), labels, alignment, and legend.
3. Return a verdict (`APPROVE` / `REVISE`), findings with file and line references, and any open questions.
