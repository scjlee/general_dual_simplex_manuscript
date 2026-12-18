# Novelty framing and Figure 2–3 redesign (discussion of 2026-12-08 to 12-09)

Lead: Claude. Restart point for the conversation on what is new in the
manuscript and how Figures 2 and 3 should show it. Nothing here is reviewed.
No figure, generator or manuscript text was changed.

## 1. Where we stand

- **Framing the user liked:** "the dual simplex structure survives any
  positive row and column scaling, and the scaling can be chosen to match the
  noise model."
- **Agreed:** drop the current Figure 2E (`Z/V` exponent table and empirical
  trend) and discuss the exponents in the text.
- **User's current text plan:** introduce the Uniform and Expression marginals
  in the Figure 3 text. The user is willing to rewrite the text for the new
  design.
- **Not yet decided:** the full Figure 2 and 3 layouts (section 4), the data
  for Figure 2C (section 5), and whether to run the new baselines (section 7).

## 2. Novelty: what is already known and what we can claim

Already in the literature (see `artifact/20261208_dual_simplex_trifactorization_literature.md`
and `artifact/20261202_introduction_literature.md`):

| Known | Not found in our two reviews |
|---|---|
| `Ṽ = W̃MH̃` (pLSA, two-way latent class analysis; Qi et al. 2026 Eq. 5) | Linked simplices `ΩMX = Σ_k` for general feasible marginals |
| CA ↔ latent class link when the fitted tables coincide (van der Heijden et al. 1999) | Using that link to choose a scaling for noisy deconvolution |
| Bi-whitening for rank estimation (Landa et al. 2022) | Its effect on W and H recovery through linked simplices |

"Combining all three" alone would read as incremental. Kleverov 2026 and
Topic-SCORE (Ke & Wang 2024) already combine scaling, SVD and simplices.

Proposed contributions:

1. **Theory.** For connected V, positive scalings `D_f V D_g` correspond one to
   one (up to overall scale) with feasible unit-sum marginals. Uniform, CA,
   Landa and no scaling are therefore members of one family, and all keep
   `ΩMX = Σ_k`. Source: package note `.ai/20261204_direct-mp-marginals-and-brine.md`,
   section 1. Inline check (not saved): on three random noiseless rank-3
   matrices, the link error was below 1e-15 for no scaling, random scaling and
   Expression scaling.
2. **Finding: the best scaling depends on the noise.** Median H RMSE over 20
   seeds:

   | Noise (level) | Uniform | Expression |
   |---|---|---|
   | Poisson (1/4) | 0.460 | 0.0096 |
   | Negative binomial (1/4) | 0.307 | 0.0088 |
   | Multiplicative (1) | 0.0088 | 0.0167 |

   Same-seed comparisons of H across the four perturbed levels: Expression lower
   in 240 of 240 for Normal, Poisson and NB, and Uniform lower in 80 of 80 for
   multiplicative noise. For W, Expression was lower in 80, 80, 79 and 19 of 80
   (Normal, Poisson, NB, multiplicative).
3. **Explanation (rank-one, fixed weights only).** If noise variance grows as
   `signal^q` and the scaling multiplies entries by `signal^p`, scaled variance
   grows as `signal^(q+2p)`; it is constant when `p = −q/2`. Poisson (q = 1)
   matches Expression and Landa (p = −1/2); multiplicative (q = 2) matches
   Uniform (p = −1). Source: package note
   `.ai/20261102_expression-uniform-landa-in-Z.md`, "Separable benchmark".

Weak points:

- **Landa ≈ Expression.** Median same-seed RMSE difference is under 0.6% for
  every noise type. Present it as a family member, not a gain.
- **No unscaled recovery baseline.** Poisson 1/16, median σ₄/σ₃: unscaled
  0.038, Expression 0.042. The data may show only that Uniform hurts.
- **No KL-NMF / pLSA comparison**, which fits the same model with a Poisson
  likelihood.
- **Narrow evidence:** k = 3 simulations with pure features and samples, no
  real data.
- **Not an exhaustive novelty search.** Read Rajkó (2006) and van der Ark &
  van der Heijden (1998), "Graphical display of latent budget analysis and
  latent class analysis, with special reference to correspondence analysis",
  in Blasius & Greenacre (Eds.), *Visualization of Categorical Data*,
  pp. 489–509. Check whether it overlays both profile simplices in CA
  coordinates. Use "to our knowledge" until then.

Sources: `figure/fig3/panelD/input_data.rds` and `figure/fig3/panelC/input_data.rds`
at manuscript commit `ab694f465d800b744468457443a97028b454a892` (generating
commits of the archives unknown). Package notes read at
`43ce1b89a9ae1005db2f5f5bd376feecb0ec0e89`.

## 3. Figure 2C: do vertices move under a different scaling?

Yes. A new scaling gives new Φ, Ψ, W̃ and H̃, so `Ω = ΦW̃` and `X = H̃Ψᵀ`
both move. What stays: a triangle exists, its corners are the same
components, and pure points stay on their corners.

- **Free version** (each scaling in its own coordinates): vertices and points
  move. Recommended.
- **Anchored version** (vertices fixed, points move inside): only mixing
  weights change, and these change very little (seed 1 below: at most 0.004).
  Rejected; it hides the real change.

Balanced Figure 1/3 archive, seed 1, noiseless: sample vertex 1 moves from
(0.25, 0.20) with Uniform to (0.19, 0.18) with Expression.

At noise level 1/16 the Uniform and Expression plots look almost the same. At
Poisson 1/4 (seed 1) Uniform collapses the true triangle: σ₂–σ₄ = 0.154,
0.150, 0.141, versus Expression 0.105, 0.0998, 0.0079. Multiplicative noise at
1/4 looks the same under both scalings, so it cannot carry a visual contrast.

## 4. Proposed figures (not approved)

**Figure 2: the dual simplex survives any scaling, so scaling can match the noise.**

| Panel | Content |
|---|---|
| A | Workflow drawn with small matrices; `(r, c)` highlighted as the one choice |
| B | Feature and sample simplices joined by `ΩMX = Σ_k` (current D, smaller) |
| C | Same noiseless data under Uniform and Expression, sample simplex, Uniform drawn as a grey outline behind |
| D | Noise variance vs signal, before and after scaling; Poisson and multiplicative, lines for unscaled, Uniform, Expression. Caption: exact only for rank one with fixed weights |

Current C (SVD derivation) moves to the supplement. If 2C stays dull, shrink
it to an inset in B.

**Figure 3: matching the scaling to the noise restores recovery.**

| Panel | Content |
|---|---|
| A | Poisson example: collapsed (Uniform) vs intact (Expression) simplex, balanced data |
| B | Total signal and noise shares (current B, right) |
| C | σ₄/σ₃ across levels, including unscaled (current C, right) |
| D | Projection error, log axis |
| E | Deconvolution error, log axis; add unscaled and KL-NMF if run |

A log axis shows the multiplicative reversal that is squashed on the current
linear axis. To the supplement: expression-bin panels, spectra, Landa.

Story: Figure 1 shows uniform DualSimplex failing under some noise; Figure 2
shows uniform scaling is not required and noise suggests the choice; Figure 3
shows the matched choice restores recovery and that the best choice changes
with the noise.

## 5. Simulation tests for Figure 2C

User's parameters (`GenerateMixture4`, n_sample 500, K = 3, 50 markers, 2,000
background, `marker_fold = c(2.5, 10)`, `SIM_PARAM = list(meanlog = c(1.5, 3.5),
sdlog = c(2, 1), weight = c(0.65, 0.35))` for both abundances, `alpha = 0.8`,
`spread_sd = 0.3`, `ceiling_quantile = 0.95`, plus pure features and samples).
`alpha = 0.8` is symmetric, so components are balanced (≈1/3 each).

Seeds 1–5, noiseless, sample-triangle edges Expression ÷ Uniform, and largest
change in any mixing weight:

| Variation | `alpha` | Edges E ÷ U | Max weight change |
|---|---|---|---|
| None | 0.8 | 0.81–0.89 | 0.007 |
| Cell size U(0.9, 1.1) | 0.8 | 0.81–0.89 | 0.007 |
| Cell size U(0.5, 2) | 0.8 | 0.83–0.88 | 0.055 |
| None | (1.6, 0.6, 0.2) | 0.65–0.91 | 0.028 |
| Library factor U(0.9, 1.1) | 0.8 | 0.81–0.89 | — |

- Feature-triangle edges change by at most 2% in every setting.
- Only unequal `alpha` (mean proportions ≈ 0.66/0.26/0.08) visibly changes the
  sample triangle; the rarest component's vertex moves inward most.
- Poisson 1/4 σ₄/σ₃: Uniform 0.52–0.99, Expression 0.08–0.11 in every setting.

**Recommendation:** 2C uses `alpha = c(1.6, 0.6, 0.2)`, equal cell and library
sizes, sample simplex only. 3A uses the balanced data behind the error panels.
Alternative: use the balanced data in both (about 15% shrinkage, visible with
the outline). The user has not chosen.

## 6. Library size

- A library factor per sample (`V* = W H D_L`) is part of the signal, not noise.
  It changes the expected value; noise is the scatter around it. Under Poisson
  noise, small libraries have larger relative error.
- The package supports it: `ApplyNBNoise(..., dispersion = 0,
  library_size_fraction = ...)` gives Poisson noise with per-sample factors.
- Uniform scaling cancels library factors exactly in noiseless data (edges
  unchanged to about 1e-13). Expression changes by under 0.3% for random
  factors up to U(0.2, 1.8).
- `ΩMX = Σ_k` holds to rounding error even with 100-fold column totals.
- **The issue is recovering H.** The package's last step chooses component
  weights so that columns of H sum to 1 (`R/dso-optimization-post-processing.R`,
  line 84). With unknown library sizes this fails. From otherwise exact
  factors, noiseless, H RMSE was up to 0.004 (U(0.9, 1.1)), 0.02 (U(0.2, 1.8)),
  0.07 (random 0.1–10) and 0.41–0.85 (factor rising with component 1).
  Normalizing column totals first gave under 0.005 in all cases, because the
  simulated components have nearly equal total expression.
- With unequal RNA content, column normalization gives RNA fractions, not cell
  fractions. V alone cannot separate library size from RNA content; state this
  assumption, since the Introduction defines proportions as cell fractions.
- Recommendation: no library variation in 2C or the main simulations;
  optional supplementary check with U(0.9, 1.1) and column normalization.

## 7. Next steps

1. Decide 2C data (unbalanced `alpha` vs balanced).
2. Draft rough 2C, 2D and 3A as separate files; leave `figure/fig2/figure2.svg`
   and Figure 3 masters untouched until approved.
3. Decide whether to propose two baselines to the package: unscaled recovery
   and KL-NMF/pLSA. They determine whether the claim is "noise-matched scaling
   improves recovery" or "corrects and generalizes DualSimplex".
4. Read Rajkó (2006) and van der Ark & van der Heijden (1998).
5. Any figure data or claim from this note needs a Codex review before commit.

## 8. Scratch files and provenance

All in `out/fig2c/`, which Git ignores; they exist only on this machine.

| File | Content |
|---|---|
| `plot.R`, `c_candidates.png` | Balanced archive seed 1, level 1/16, Uniform/Expression/Landa |
| `plot2.R`, `d_quarter.png` | Same seed, Poisson and multiplicative at level 1/4 |
| `unbalanced.R`, `unbalanced.png` | User parameters, `alpha` 0.8 vs (1.6, 0.6, 0.2) |
| `cellsize.R`, `cellsize.png` | Cell-size variation |
| `library.R`, `library.png` | Library factors before Poisson noise (plot not inspected) |
| `totals.R` | Large column totals and H recovery |

- Scripts load GeneralDualSimplex 0.44.0 from `/tmp/gdslib`, built from
  `18a2f2151b6d3601e033c3d10f96765259b34394` (rebuild as in
  `figure/fig3/README.md` if `/tmp` was cleared). `GenerateMixture4` code is
  unchanged at 0.47.0 (`43ce1b89a9ae1005db2f5f5bd376feecb0ec0e89`).
- Archive: `/data/k3_simulation_balanced-population_with-pure_both-marginals_coord-optimization.rds`.
- Scalings, projections and factor checks are reimplemented in base R; the
  solver was not run. Poisson depth is set per replicate so that the noise
  level is 1/4, not pooled over 20 replicates as in Figure 1.
- Plots are rotated to the noiseless Uniform triangle (SVD axes 2–3 can be
  arbitrary), with a shared axis range for each simplex.
