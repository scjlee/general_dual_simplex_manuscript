# Expression vs Landa scaling in unbalanced data

Date: 2026-12-23. Lead: Claude Opus 5.6. Status: exploratory, not independently reviewed.
Package: GeneralDualSimplex 0.49.0 (`69f2b577787720e0595f7cd17d2318c22e84a67e`). Manuscript commit when run: `652e424e9c6acebfe66903237a25860f07e512ee` plus uncommitted edits.
Script: `artifact/20261223_expression_landa_unbalanced.R` (about 1 min). Results: `artifact/20261223_expression_landa_unbalanced.csv` (150 runs). A second run gave an identical CSV.

## Question

The user recalled that stronger markers do not change how Expression relates to Landa. The Lead had predicted that they would.

## Result

- **Balanced components: the user is right and the Lead's prediction failed.** The two scalings stay nearly identical at every marker strength.
- **Unbalanced components: they separate**, and stronger markers usually widen the gap. The exception is RNA content with many markers, where the gap shrinks.
- The gap stays far smaller than that between either scaling and Uniform.

## Setup

Three components, 500 samples, 5 seeds, the manuscript's `GenerateMixture2` settings, without its added pure features and samples. Marker folds are 2.5–10 times 1, 10 or 1,000. Two marker contents: few (50 per component, 2,000 background) and many (500 per component, 500 background).

- **Marker number:** 100%, 30% and 10% of the markers kept.
- **Abundance:** Dirichlet parameters 1.6, 0.6 and 0.2 (0.8 each when balanced).
- **RNA content:** columns of `W` multiplied by 1, 3 and 10.
- **All:** the three together. The component with most markers and highest abundance has the lowest RNA content, so the effects may partly cancel.

Subspace gap: sine of the largest angle between the noiseless rank-3 feature subspaces of `Z` (0 = identical). Errors: projection RMSE as in `EvaluateBenchmark` (`oracle_rmse`), under Poisson noise at SNR 1, for features detected in at least 5% of samples.

## Medians over 5 seeds (arrows: weakest to strongest markers)

| Markers | Design | Gap, Landa vs Expression | Gap, Uniform vs Expression | Landa H error vs Expression | Landa W error vs Expression | Uniform / Expression, H error |
|---|---|---|---|---|---|---|
| Few | Balanced | 0.0004 → 0.0005 | 0.66 → 0.68 | −0.009 → −0.008% | −0.01 → +0.06% | 7.7 → 4.8 |
| Few | Marker number | 0.001 → 0.003 | 0.66 → 0.68 | +0.009 → −0.002% | −0.02 → +0.11% | 13 → 7.2 |
| Few | Abundance | 0.002 → 0.016 | 0.71 → 0.73 | +0.003 → −0.03% | +0.02 → +0.16% | 8.7 → 4.7 |
| Few | RNA content | 0.050 → 0.110 | 0.67 → 0.69 | +3.4 → +7.6% | +1.2 → +1.2% | 2.3 → 2.2 |
| Few | All | 0.059 → 0.097 | 0.66 → 0.68 | +1.6 → +2.9% | +0.23 → +0.22% | 3.9 → 4.1 |
| Many | Balanced | 0.001 → 0.003 | 0.64 → 0.65 | +0.02 → +0.03% | +0.03 → +0.10% | 2.8 → 2.2 |
| Many | Marker number | 0.021 → 0.052 | 0.66 → 0.65 | +0.08 → +0.24% | +0.24 → +1.2% | 4.1 → 2.7 |
| Many | Abundance | 0.014 → 0.079 | 0.65 → 0.66 | +0.02 → +0.27% | +0.42 → +5.7% | 3.2 → 2.5 |
| Many | RNA content | 0.044 → 0.021 | 0.67 → 0.67 | +1.2 → +0.07% | +0.46 → +1.8% | 2.3 → 1.6 |
| Many | All | 0.060 → 0.066 | 0.68 → 0.68 | +0.20 → +0.55% | +0.15 → +0.20% | 2.5 → 1.9 |

In the 120 unbalanced runs, Expression had lower error than Landa in 93 for H and 97 for W, and lower error than Uniform in all 120 for both. In the 30 balanced runs, Expression beat Landa in 15 (H) and 19 (W). Single-run differences ranged from −0.4% to +8.6% for H and −0.5% to +7.7% for W (positive: Landa worse).

## Why

The two scalings coincide when dividing by the row and column sums already balances the table: `Σ_j V_ij / (r_i c_j)` is the same for every row, and the matching sum over rows is the same for every column. Equal components meet this at any marker strength. With equal blocks the largest relative difference in entry weights was below 3e-15 (end of the script). A rank-1 table is another sufficient case, not a requirement.

## Limits

One noise model, one SNR, 5 seeds, rank 3, projection error only. Why Expression has the lower error is untested. "Expression beats Landa" is not supported as a general claim. Follow-up conditions are in `todo.md`.
