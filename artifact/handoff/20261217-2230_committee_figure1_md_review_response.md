# Committee Review Response: `text/result/figure1.md` and `figure/fig1/caption.md`

- **Request file:** `artifact/handoff/20261217-2230_committee_figure1_md_review.md`
- **Files reviewed:** `text/result/figure1.md` (primary), `figure/fig1/caption.md` (companion)
- **Committee members (both read-only, both independently inspected saved `.rds` inputs + archive, both archived after reading final activity):**
  - **Claude Opus 5.5** (`high`, `profile=Advisor - Claude`, agent `9f6e091e-6ab0-42cf-861d-d02e9191c816`) — Verdict: **Approve with minor revisions**
  - **Codex GPT-6.3-Astra** (`high`, `profile=Advisor - Codex` with user override `codex/gpt-6.3-astra`, agent `31ec6170-1324-4201-87f5-3adba2485427`) — Verdict: **Major revision of the interpretation** (numerical foundation sound; approve after causal/phrasing fixes and reducing numerical density)

---

## 1. Unanimous Numerical Audit

Both reviewers independently checked every quoted RMSE, spectral ratio, bin share, signal/noise share, cutoff, and exclusion count in `text/result/figure1.md` and `figure/fig1/caption.md` directly against `figure/fig1/panelB–F/input_data.rds`, `figure/fig1/panelD/standalone/spectra.rds`, `figure/fig1/figure1_components.Rmd`, and `/data/k3_simulation_balanced-population.rds`.

- **Result:** **Every single quoted individual number reproduces at the stated precision** (rounded from unrounded values; `≤ 10⁻¹⁴` noiseless bound, `< 0.33` raw ratio bound, and `< 0.2` percentage-point mean covariance bound all verified).
- **One derived ratio error caught by both:** `"more than fiftyfold"` (`figure1.md:7`) holds for all three **medians** (`54.50×` Normal, `55.06×` Poisson, `55.63×` NB), but **fails for the Poisson mean** (`49.38×`). Dropping means from P2 fixes both the error and numerical density.

---

## 2. Unanimous Required Fixes (Caught Independently by Both Reviewers)

1. **Fix the `"more than fiftyfold"` comparison (`text/result/figure1.md:7`):**
   - Drop means from P2; report medians only (`1.49 × 10⁻⁵` for $\widehat{W}$ and `8.70 × 10⁻³` for $\widehat{H}$ at SNR $10^0$, ~14-fold and ~55-fold below the medians of the other three models).
2. **Fix per-feature SNR invariance under two-sided Sinkhorn scaling (`text/result/figure1.md:15`):**
   - Row scaling alone ($a_i$) cancels in $\operatorname{Var}_j(a_i b_j s_{ij}) / \operatorname{Var}_j(a_i b_j e_{ij})$, but column scaling ($b_j$) does **not**.
   - Both verified this directly in the archive: Astra showed Normal SNR $10^1$ seed 1 `background1390` shifts from `0.004527` to `0.005134` (`b_j` spans `0.833–1.084`); Opus showed column factors span up to `1.48×` (Normal), `1.34×` (Poisson), `1.14×` (NB), and `1.02×` (Mul), with median per-feature noise-to-signal change ~10% (Normal) and ~3% (others), and 0.1–7% of features shifting >2×.
   - Fix: state that *row* scaling alone preserves a feature's signal-to-noise variance ratio while changing its weight in total variance, whereas Sinkhorn scaling also applies column weights that can slightly alter per-feature ratios.
3. **Fix `"matching global SNR primarily constrained noise in the high-expression bin"` (`text/result/figure1.md:15`):**
   - False for clipped normal: before scaling, high-expression features hold only `43%` of Normal's noise (`3.98` of `9.33` percentage points); middle (`3.90`) + low (`1.45`) hold more (`5.35`).
   - Fix: state that because high-expression features carried over 90% of raw variance, matching global SNR left low-expression features with higher noise than signal before scaling under clipped normal, Poisson, and NB noise, whereas signal remained dominant in the low bin under Mul.
4. **Soften `"accounts for a major part of the model-dependent loss"` (`text/result/figure1.md:9`):**
   - For $\widehat{W}$ under Normal SNR $10^3$, projection RMSE is ~1% of deconvolution RMSE (`8.15 × 10⁻⁷` vs. `8.19 × 10⁻⁵`); for $\widehat{H}$, squared median ratios give ~30–40%; and Panel B uses clipped/renormalized estimates (both independently verified the 2 H runs where `rmse < oracle_rmse`).
   - Fix: say substantial representation errors were already present in the estimated subspace before vertex fitting (especially for $H$), whereas larger deconvolution errors in several conditions (especially for $W$) point to additional contributions from vertex fitting, factor coupling, and post-processing that Figure 1 does not separate. Also note `W` is column-normalized to feature shares before oracle projection.
5. **Tighten causal claims to match Figure 1's actual Before/After controls (`text/result/figure1.md:13,15`):**
   - Only Panels D–F compare Before vs. After scaling; Panels B–C run only the uniformly scaled pipeline.
   - Replace `"showing that variance redistribution alone does not impair recovery"` (line 13) with `"showing that variance redistribution itself need not impair recovery (Fig. 1B)"` or `"Multiplicative noise produced a similar post-scaling distribution while maintaining low recovery errors (Fig. 1B)."`.
   - Replace `"Upweighting low-expression features therefore caused..."` and `"impairs subspace estimation"` (line 15) so the closing distinguishes demonstrated Before/After effects (spectral separation and low-bin noise concentration in D–F) from associated recovery patterns (B–C), and accurately describes Mul as having noise SD proportional to expression (not uniform bin-level relative noise—Opus showed Mul's bin noise/signal ratio is `0.10`, `0.059`, `0.055`, explaining why total noise share fell `9.1% → 5.5%`).
6. **Fix author citation (`text/result/figure1.md:5` and future Fig. 1A artwork pass):**
   - `Kleverov and Aladyeva, 2026` → **`Kleverov et al., 2026`** (four authors; Genome Biology 27:25, Kleverov and Aladyeva co-first authors).
7. **Fix covariance phrasing and rank-plot wording (`text/result/figure1.md:13,15` and `figure/fig1/caption.md:18–29`):**
   - Write **`0.2 percentage points`** (not `0.2%`) and note it is the condition mean (individual runs reach up to `0.53` percentage points). In `caption.md`, specify **twice** the signal–noise covariance (`2 Cov(S, E)`) is omitted and total observed variance is the denominator.
   - In Panel E, averages are computed **at each rank** across replicates (feature identities vary across runs), and ranks come from **observed row totals before scaling** (`718 / 718 / 717` features).
8. **Reduce numerical density (`text/result/figure1.md:7,11,15`):**
   - Both reviewers flagged P2, P4, and P6 as overcrowded with inline numbers (15–20 numbers per paragraph). Drop means in P2, trim secondary ratio pairs in P4, keep low-bin and total shares in P6 (consider splitting P6 into two paragraphs: pre-scaling distribution vs. post-scaling mechanism & closing).

---

## 3. Additional Reviewer-Specific Catches

**From Opus 5.5:**
- **Same-SNR anchor in P2 (`figure1.md:7`):** Normal at `10⁴` (`Ŵ = 1.25 × 10⁻⁵`) is smaller than Mul at `10⁰` (`1.49 × 10⁻⁵`), so calling Normal `10⁴` "degraded" and Mul `10⁰` "accurate" needs a same-SNR comparison: Normal at `10⁴` is **81-fold** ($\widehat{W}$) and **345-fold** ($\widehat{H}$) higher than Mul at `10⁴`.
- **P4 wording (`figure1.md:11`):** Under Mul, the spectral drop *sharpened* (`σ₃/σ₄` median `11.7 → 43.7`), not merely "remained sharp"; say `"the median ratio fell 3.6- to 3.7-fold"` (individual replicates span `2.8–4.7×`); `"increasing the separation"` instead of `"widening ... gap"`; add Normal `10⁴` (`σ₄/σ₃ = 0.61`, median $\widehat{H}$ RMSE `0.026`) alongside NB `10¹` as examples where spectral ratio alone does not predict severe failure.
- **P5 wording (`figure1.md:13`):** `"absorbed most"` (not `"nearly all"`, since NB is `85.0%`); optional tail-concentration finding from `panelE/input_data.rds` (`rank`): the lowest 50 ranks (`2.3%` of features) hold `50%`, `51%`, and `46%` of post-scaling variance under Normal, Poisson, and NB vs. `3.6%` under ∅ and Mul.
- **Caption (`figure/fig1/caption.md`):** Define `Normal` (`Normal denotes clipped normal noise`); unify D-left normalization description (since $\sigma_1 = 1$ for $Z$, both Raw and Scaled divide by $\sigma_1$ then by the sum of squares from component 2 onward); standardize `rank-3` vs. `rank-three`.
- **Formatting/precision:** Use `0.0449` (3 sig figs, matching rest of P2) instead of `0.045`.

**From Astra 6.3:**
- **Precision in P2 & P3 (`figure1.md:7,9`):** Use `"generally increased"` (Normal $\widehat{H}$ median dips slightly `0.484 → 0.474` from `10¹` to `10⁰`); avoid saying Poisson and NB `"plateau"` at `10⁰` (only one endpoint is tested); specify `"severe noise"` explicitly (`Normal ≤ 10²`, `Poisson` and `NB` at `10⁰`); define `RMSE` at first use; replace `"noise components (i ≥ 4)"` with `"remaining singular components (i ≥ 4)"` and `"this drop collapsed"` with `"the relative separation narrowed"`.
- **Enclosing upper-bound rounding (`AGENTS.md`):** If ranges like `2.06–2.17 × 10⁻⁴`, `0.474–0.484`, `0.257–0.259`, `92.1%–97.3%`, `9.1%–9.3%` are read as strict enclosing bounds, upper endpoints round up (`2.18`, `0.485`, `0.260`, `97.4%`, `9.4%`); better to drop unnecessary ranges or phrase as approximate descriptive medians.
- **Multiplicative gamma naming:** Note `"multiplicative gamma noise (Mul)"` once so it is distinguished from the package's separate lognormal implementation.
- **Artwork notes (future pass):** Fig. 1A cites `Kleverov and Aladyeva (2026)` (should be `Kleverov et al. (2026)`); Fig. 1D left labels axis `k` / `σₖ` instead of `i` / `σᵢ`.
- **Proposed house rule (`2026-12-17`):** *"Before claiming that a quantity is invariant under diagonal scaling, derive its transformation under both row and column factors and check a saved example."*
