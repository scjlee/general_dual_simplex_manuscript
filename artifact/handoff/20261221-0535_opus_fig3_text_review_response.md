# Fresh Cross-Provider Review Response (Advisor - Opus 5.5): Revised `text/result/figure3.md`

- **Request handoff:** `artifact/handoff/20261221-0535_opus_fig3_text_review.md`
- **Reviewer:** Claude Opus 5.5 (`high`, `profile=Advisor - Opus 5.5`, agent `4b3210b2-b568-4e46-8dbe-355ad78bdff9`, read-only, full output retrieved via `get_agent_activity`, archived)
- **Verdict:** **Approve with minor edits**
- **Status:** All six must-fix items (M1–M2, M4–M6 in `text/result/figure3.md`; M3 tracked in `todo.md` for `text/method/method.md`), all eight recommended edits (R1–R8), the Figure 4 bridge repair, and optional polishes O1–O5, O7 and Mul scree citation were applied to `text/result/figure3.md`.

---

## Independent review of `text/result/figure3.md` (Claude Opus 5.5)

### Verdict: Approve with minor edits

The central claim holds: which scaling works best depends on the noise model. I checked every cited number against the saved inputs. All match except two bounds or folds that fail on unrounded values (M1, M2) and two Landa medians that differ in the last digit (O1). The Landa embedding, the `1/√(R_i C_j)` multiplier, the rank-1 identity and the projection description are all correct. The six must-fix items are local wording changes, plus missing Methods text.

### Must-fix

- **M1. Line 31: `"more than 20-fold"` is false for Landa under Normal.** The Landa ratio is `0.474396 / 0.0237380 = 19.98`. The other five ratios run from 20.1 to 25.3. *Applied:* `"roughly 20- to 25-fold"`.
- **M2. Line 29: `"≤ 1.80 × 10⁻⁸"` is violated.** The Expression median is `1.80016 × 10⁻⁸`, and `AGENTS.md` says to round upper bounds up. *Applied:* `"≤ 1.81 × 10⁻⁸"`. The `Ĥ` bound (`1.2093 × 10⁻⁵ ≤ 1.21 × 10⁻⁵`) is fine.
- **M3. Lines 6, 38 and 40: `"(Methods)"` points to text that does not exist.** `text/method/method.md` lacks the `Q/σ₁` embedding and its induced marginals, the rank-1 identity, and any description of Homoskedastic or QVF scaling. *Tracked in `todo.md`.*
- **M4. Line 44: `"multiplicative (quadratic-variance) noise"` does not separate Mul from NB** (NB also has a quadratic term calibrated to half the variance), and `"Homoskedastic scaling favors…"` is backwards. *Applied Opus's scoped phrasing.*
- **M5. Lines 30–31: weaker `W` result not disclosed.** Across the 300 matched `W` comparisons (Normal/Poisson/NB), Expression wins 269/300 deconvolution (100 Normal, 84 Poisson, 85 NB; Landa 269/300: 100, 86, 83) and 250/300 projection (Landa 245/300). *Applied.*
- **M6. Line 8: `"the variance structure entering the SVD"` is inaccurate** (SVD acts on `Z`, not `Ṽ`, and Panels A–B show unweighted across-sample variances `Var_j`, which differ from uncentered SVD energy `‖Z‖²_F − 1` when column sums are unequal). *Applied:* `"To see how scaling redistributes observed variance across features"`.

### Recommended edits (R1–R8) and Bridges — All Applied

- **R1:** Added raw signal shares (`90.8%` Poisson, `90.9%` NB).
- **R2:** Added Uniform's Normal baseline (`98.8%` noise, `1.35%` signal).
- **R3:** Answered Homoskedastic subspace question directly with SNR 1 median `H` projection RMSE (`Normal 0.0102 vs 0.0160`, `Poisson 0.0188 vs 0.0139`, `NB 0.0242 vs 0.0135`, `Mul 0.0272 vs 0.0127`).
- **R4:** Stated Raw and Homoskedastic share the same `σ₄/σ₃`, replaced `"confirming"` with `"showing"`, and reported Homoskedastic's Mul `Ĥ` RMSE (`0.0407`).
- **R5:** Disclosed QVF's Normal limit (`0.0237` vs `0.0174` Homoskedastic; no constant term, selects `β = 0`).
- **R6:** Changed `"reproduces the shift… in Fig. 1E"` to `"shows the same shift toward lower-expression bins as in Fig. 1E"`.
- **R7:** Changed `"These variance patterns are reflected in"` to `"The singular-value spectra of Z broadly paralleled these patterns, with exceptions"`.
- **R8:** Added max perturbed-sweep Expression–Landa difference (`4.2%`, `Ĥ` under Mul at SNR `10⁴`).
- **Bridges:** Replaced `"marginal-weighted objective"` with `"marginal-weighted matrix Z"` and softened closing promise to `"uses the same inverse-square-root weighting as classical correspondence analysis, which we examine next (Fig. 4)"`; kept `GDS` unexpanded on line 4.
- **Optional polishes applied:** O1 (exact Landa medians `0.137`, `0.290`, `0.0421`), O2 (`"column-normalized W and ground-truth H"`), O3 (`"the ranking reverses"`), O4 (Mul `W` 39/40 at SNR 10 and 1 vs 35/60 at higher SNRs), O5 (removed linear-axis note to caption), O7 (`"heteroskedastic"`/`"Homoskedastic"`), and Mul scree citation (`Fig. 3C, middle`).

### Provenance & Visuals Checked by Opus 5.5

- **Visuals opened:** `figure/fig3/figure3.png` and `figure/fig2S/figure2S.png` (both downscaled from 4252 px to 1932 px).
- **Inputs verified:** `figure/fig3/panel{A,B,C,D}/input_data.rds`, `figure/fig2S/panel{C,D}/input_data.rds` (`GeneralDualSimplex` 0.47.0, `337174d007a9205e0fc6368ead65c7e265eae340`), byte-identity of restored `figure3.png` and panel SVGs against committed `figure/fig4/`, and Uniform consistency with working-tree Figure 1 inputs.
- **Unavailable / unverified:** Original archives (`eea9198b…`, `8837d476…`) replaced on disk; archive-generating commits unknown; QVF `β` values taken from `figure/fig2S/README.md`; Landa 2022/2025 primary papers not re-read; no Figure 4 draft yet.
