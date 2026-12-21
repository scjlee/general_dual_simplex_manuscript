# Independent Review Response (Advisor - Astra 6.3): Restoring Figure 4 as Figure 3, CA/Education Figure 4, TCGA Figure 5, and Bridge from Figure 2

- **Request handoff:** `artifact/handoff/20261220-2005_astra_fig3_fig4_narrative_review.md`
- **Lead feedback audited:** `artifact/handoff/20261220-2005_lead_fig3_fig4_narrative_feedback.md`
- **Reviewer:** Codex GPT-6.3-Astra (`high`, `profile=Advisor - Astra 6.3`, agent `3ce779b9-05e6-4e3f-88b2-d2cea895a9c5`, read-only, full output retrieved via `get_agent_activity`, already archived at `2026-12-20T20:13:21Z`)
- **Lead post-review verification (600 dpi zoom `out/fig3-4/eq2_zoom.png`):** Confirmed Astra 6.3's correction on the CA Frobenius-norm equation in `out/fig3-4/page-2.png` — both exponents are negative (`D_r^{-1/2}` and `D_c^{-1/2}`). Lead's earlier sign-typo call is withdrawn.

---

# Independent review — Figures 2–5

**Verdict: Restore the simulation figure as Figure 3. Retain CA/education as Figure 4 and TCGA as Figure 5, conditional on Figure 4 demonstrating something that classical CA alone cannot deliver. Rewrite both stale Results sections before proceeding.**

The strongest scientific finding is that **the relative performance of scaling choices reverses with the noise model**. The manuscript should make that reversal central. The current draft incorrectly claims improvement under multiplicative noise and overstates the evidence for a mechanism.

I formed this assessment from the primary materials and saved results before reading the Lead’s feedback. I agree with most of the Lead’s empirical diagnosis, but disagree with several mathematical and causal interpretations, including the alleged sign error in the CA equation.

## 1. Restored Figure 3 — critical audit

### 1.1. The principal result

I recommend the heading **“The effect of scaling on deconvolution depends on the noise model.”**

The following table gives median $H$ deconvolution RMSE at nominal SNR 1. Smaller values indicate better recovery.

| Noise | Uniform | Expression | Landa | Homoskedastic | QVF |
|---|---:|---:|---:|---:|---:|
| Clipped Normal | 0.474 | 0.0236 | 0.0237 | **0.0174** | 0.0237 |
| Poisson | 0.479 | 0.0200 | 0.0198 | 0.0292 | 0.0198 |
| NB | 0.484 | **0.0192** | 0.0192 | 0.0371 | 0.0199 |
| Mul | 0.00870 | 0.0174 | 0.0174 | 0.0407 | **0.00862** |

Sources: `figure/fig4/panelD/input_data.rds`, Panel E, and `figure/fig2S/panelD/input_data.rds`, Panel E, at manuscript commit `c473e8572d299842290c8e4240ed6abaa4749ec2`. Package provenance is detailed in §6.

The matched comparisons are particularly compelling.

- **Under Normal, Poisson and NB**, Expression and Landa each produced lower $H$ projection and deconvolution RMSE than Uniform in all 300 matched comparisons.
- **Under Mul**, Uniform produced lower $H$ projection and deconvolution RMSE than either alternative in all 100 matched comparisons.
- **For $W$, the pattern is weaker.** Uniform beat Expression on Mul deconvolution in 74/100 comparisons and on Mul projection in 55/100. Expression beat Uniform on $W$ deconvolution in 100/100 Normal, 84/100 Poisson and 85/100 NB comparisons.

Source: `figure/fig4/panelD/input_data.rds`, metrics `oracle_rmse` and `rmse`, matched by seed, noise model and perturbed SNR, same manuscript commit.

These results require a substantive correction to the stale text. The prediction that Expression and Landa would improve recovery under multiplicative noise **failed**. The reversal strengthens the argument for allowing different scalings.

The count comparisons are descriptive. The same seeds recur across SNRs, so these are not independent observations for significance testing.

### 1.2. Audit of the stale Figure 3 paragraphs

| Location | Assessment | Required correction |
|---|---|---|
| Heading | Overclaim | “Prevent noise amplification” is contradicted by Normal and obscures the Mul reversal. |
| Opening paragraph | Overgeneralized | Heteroscedasticity can impair ordinary spectral estimation. It does not establish that PCA necessarily fails. Distinguish PCA from the uncentered SVD actually benchmarked. |
| Landa introduction | Incomplete | Explain that GDS embeds Poisson bi-whitening through data-dependent scaling and induced marginals. |
| Panel A, scaled matrix | Mostly correct | Expression preserves raw variance shares by construction. Landa approximately preserves those shares in this simulation. |
| Panel A, $Z$ | Misleading | “Mild redistribution” is especially inaccurate under Normal. |
| Panel B | Partly correct | Separate the high-bin signal share, total signal share and noise share within each bin. |
| Panel C | Incorrect | Normal retains substantial relative spectral separation under Expression/Landa. Uniform has the smaller Mul ratio throughout the sweep. |
| Panels D–E | Incorrect | The blanket improvement claim fails under Mul. Recovery of $W$ and $H$ also behaves differently. |
| Closing inference | Unsupported causality | Improved projection and recovery coincide. The comparison does not isolate the effect of subspace estimation from subsequent fitting and reverse scaling. |

Remove both occurrences of “significantly” unless supported by a specified statistical analysis.

### 1.3. Panels A–B contain a stronger story than the draft recognizes

At nominal SNR 10, the saved inputs show the following mean shares of total observed variance.

| Noise | Uniform noise | Expression noise | Landa noise |
|---|---:|---:|---:|
| Normal | 98.8% | 61.5% | 61.2% |
| Poisson | 89.4% | 23.4% | 23.4% |
| NB | 80.8% | 16.2% | 16.2% |
| Mul | **5.46%** | 7.37% | 7.37% |

Source: `figure/fig4/panelB/input_data.rds`, `total`, manuscript commit `c473e8572d299842290c8e4240ed6abaa4749ec2`. The denominator includes signal–noise covariance.

Three findings deserve explicit treatment.

- **Normal redistribution is substantial.** Under Expression, the high-expression bin falls from 92.2% of raw variance to 33.6% in $Z$. The low-expression bin rises from 1.50% to 43.3%. Under Landa the corresponding high- and low-bin shares in $Z$ are 33.9% and 43.0%.
- **Poisson noise is distributed remarkably evenly across expression bins** under Expression and Landa, approximately 7.8% of total variance per bin. Under Mul, Uniform produces an analogous pattern of approximately 1.8% per bin.
- **Most variance need not be signal for recovery to remain accurate.** Under Normal, Expression has only 38.5% signal variance, yet median $H$ projection RMSE is 0.00503, compared with 0.258 under Uniform.

Sources: `figure/fig4/panelA/input_data.rds`, `scaled` and `standardized`; `panelB/input_data.rds`, `bins` and `total`; `panelD/input_data.rds`, `oracle_rmse`, same manuscript commit.

The second finding is an excellent bridge to the variance model. Describe it as **approximately equal aggregate noise contributions across three bins**. This does not establish equal variance for every entry or feature.

The third finding is particularly important. Total noise variance and the spectral perturbation that changes a leading subspace are different quantities. The results support that distinction. They do not establish how noise energy is distributed across individual singular directions.

### 1.4. Panel C needs a more precise interpretation

At nominal SNR 10, the median fourth-to-third singular-value ratios are approximately:

| Noise | Raw | Uniform | Expression | Landa |
|---|---:|---:|---:|---:|
| Normal | 0.0324 | 0.892 | 0.138 | 0.137 |
| Poisson | 0.0480 | 0.934 | 0.0542 | 0.0542 |
| NB | 0.0681 | 0.708 | 0.0443 | 0.0443 |
| Mul | 0.0851 | 0.0229 | 0.0420 | 0.0421 |

Source: `figure/fig4/panelC/input_data.rds`, `ratios`, manuscript commit `c473e8572d299842290c8e4240ed6abaa4749ec2`.

The implications are consequential.

- The main scree plots show NB and Mul only. Normal appears in the ratio plot and the supplementary scree plot.
- Expression/Landa retain substantial separation under Normal, although Raw has a smaller ratio.
- Uniform performs better on this ratio throughout the Mul sweep, including weak noise.
- Under Poisson, **Raw has a smaller median ratio than Expression despite the better $H$ recovery with Expression than with Homoskedastic GDS**. This is an especially useful qualification of the proposed mechanism.

A small ratio describes relative spectral separation. It does not establish correct recovery of the true subspace, and especially does not establish correct recovery of both factors.

Also clarify that the normalized scree ordinates divide singular values by nontrivial squared spectral energy. They are neither singular values in the original units nor proportions of explained variance. Raw uses a separate preliminary normalization. The ratio plot is easier to interpret across scalings.

### 1.5. Landa and the missing baselines

I would retain Landa as a named theoretical benchmark but reduce its visual prominence.

The implementation forms a Poisson variance-balanced matrix

$$
Q = D_f V_{\mathrm{obs}} D_g,
$$

and embeds $Q / \sigma_1(Q)$ into GDS. If $\ell, h$ are its positive unit leading singular vectors, the induced unit-total marginals are $\ell_i^2, h_j^2$.

Source: `../general_dual_simplex/R/dso-scaling.R`, `ScaleDSO`, GeneralDualSimplex 0.47.0, commit `337174d007a9205e0fc6368ead65c7e265eae340`.

For a positive separable mean matrix $\mu_{ij} = \alpha_i \beta_j$, Expression and normalized Landa coincide. With fixed population weights, their effective multiplier is proportional to $\mu_{ij}^{-1/2}$, whereas Uniform uses a multiplier proportional to $\mu_{ij}^{-1}$.

This provides a useful benchmark for interpreting linear versus quadratic variance. It does **not** establish why these particular rank-three simulations produce closely matching Expression and Landa results.

Source: `../general_dual_simplex/.ai/20261102_expression-uniform-landa-in-Z.md`, “Separable benchmark and different noise models”, commit `7b3fb6dd139bbe8637f946dd0c4cdfa11de23ed7`.

**My preferred design** is to show Uniform, Expression and Homoskedastic prominently, retain a compact Landa comparison, and explicitly reference QVF in the supplement.

Homoskedastic answers the essential question of whether marginal weighting improves recovery relative to the unscaled SVD subspace. QVF addresses the practical question of whether a data-driven choice can perform competitively when the noise model is unknown. Both add more information than duplicating nearly superimposed Expression/Landa curves.

### 1.6. Graphical and data corrections before promotion

- **Expose the Mul reversal.** Add paired log RMSE ratios against Uniform or a separate magnified view. If using logarithmic RMSE axes, separate the noiseless control to avoid compressing the perturbed conditions.
- Use $W, H$ in that order throughout, matching Figure 1. Use Normal, Poisson, NB, Mul consistently.
- Harmonize SNR labels with Figure 1. Use 10 and 1 at the low end.
- Label Panel B explicitly as a comparison of raw data and $Z$ at SNR 10. Its current heading does not establish either point.
- Distinguish “Raw” as a spectral diagnostic from Homoskedastic GDS as a fitted recovery baseline.
- Align the expression bins. Figure 1 uses fixed rank boundaries and paired complete runs. The proposed Figure 3 filters inactive features and uses pooled `ntile` ranks across scaling series, conditions and runs. This can split equal ranks at bin boundaries.
- Figure 1E–F excludes four Normal runs at SNR 10, retaining 16. The proposed Figure 3 uses 20 seeds. Avoid describing one as a direct reproduction of the other until reconciled.
- Reconcile the different archive generations before publication. Existing saved panels can support the current review.

Sources: `figure/fig1/figure1_components.Rmd`, feature-data section; `figure/fig1/README.md`, Data; `figure/fig4/extract_data.R:87–146`; `figure/fig4/render_plots.R:98–158`; `todo.md`, Figures 1 and 4, manuscript HEAD `c473e8572d299842290c8e4240ed6abaa4749ec2`, with the working-tree Figure 1 changes distinguished in §6.

## 2. Bridge from Figure 2 to Figure 3

**The structural handoff is already good.** The last sentence of `text/result/figure2.md` promises precisely the comparison that restored Figure 3 should deliver.

The stale opening breaks that continuity by introducing a broad discussion of PCA and Landa before answering the question about Uniform and Expression.

I would retain the current Figure 2 ending and open Figure 3 approximately as follows:

> We next asked whether changing the profile weights improved recovery under noise. We compared Uniform and Expression scaling across the four noise models introduced in Fig. 1. We also evaluated a scaling derived from Poisson bi-whitening, which provides a benchmark for balancing noise variance across rows and columns.

Then connect directly to Figure 2's entry multiplier. Under Expression, using raw row and column totals $R_i, C_j$,

$$
Z_{ij} = \frac{V_{\mathrm{obs},ij}}{\sqrt{R_i C_j}}.
$$

Under Uniform, $Z$ is proportional to the Sinkhorn-scaled matrix. This explains why Expression can leave the variance shares of $\widetilde V$ unchanged while substantially changing them in $Z$.

Three additional repairs would improve continuity.

- Use **marginal-weighted SVD**, **marginal-weighted matrix $Z$**, **Uniform scaling** and **Expression scaling** throughout.
- Describe Panel D as orthogonal projection of true factors onto estimated reconstruction subspaces in the original factor spaces. “Project onto GSVD coordinates” misstates the benchmark. $W$ is evaluated as column shares.
- Distinguish the least-squares component scaling in Figure 2 from the clipping, normalization and component matching used in processed benchmark RMSE. Projection RMSE is not generally a lower bound on that processed error.

Source: `../general_dual_simplex/R/benchmark.R`, `EvaluateBenchmark`, GeneralDualSimplex 0.47.0, commit `337174d007a9205e0fc6368ead65c7e265eae340`.

## 3. Figure 4 — CA, education and Poisson noise

### 3.1. Equation-by-equation audit

**I disagree with the Lead about the alleged sign typo.** I reopened `out/fig3-4/page-2.png`. The right-hand factor in the weighted Frobenius norm visibly reads $D_c^{-1/2}$. The final definition of $Z$ also has the negative exponent. I would retain those expressions.

The substantive missing step concerns centering and rank.

Let $Y$ be the count table, $N = \sum_{ij} Y_{ij}$, and set $P = Y / N = \widetilde V$ under Expression scaling with $T = 1$. Let $r, c$ be the positive row and column masses of $P$.

**First equation.** Correct under these definitions:

$$
\frac{\chi^2}{N} = \sum_{ij} \frac{(P_{ij} - r_i c_j)^2}{r_i c_j}.
$$

For general $T$, the independence table for $\widetilde V$ is $r c^T / T$. The stale formula silently specializes Figure 2's convention to unit total.

**Second equation.** Correct provided the weights remain fixed at the observed margins:

$$
\sum_{ij} \frac{(P_{ij} - \widehat P_{ij})^2}{r_i c_j} = \left\| D_r^{-1/2} (P - \widehat P) D_c^{-1/2} \right\|_F^2 = \| Z - \widehat Z \|_F^2.
$$

Define $\widehat Z$ explicitly using those same margins. Recalculating the margins from each candidate approximation changes the optimization problem.

**Truncated-SVD claim.** Correct for ordinary rank-constrained weighted least squares, with an essential explanation:

$$
Z_0 = D_r^{-1/2} (P - r c^T) D_c^{-1/2} = Z - \sqrt r \sqrt c^{\,T}.
$$

Thus,

$$
\frac{\chi^2}{N} = \| Z_0 \|_F^2 = \sum_{i \ge 2} \sigma_i^2.
$$

Retaining the independence component and the leading $k-1$ components of $Z_0$ gives a rank-$k$ approximation of $Z$. With connected support the leading independence pair is unique up to sign. With a tied leading singular value, choose that pair explicitly.

Selected subtleties to preserve:

- Classical CA maximizes retained inertia at a given dimension. There is no guarantee that a particular small dimension retains “most” of it.
- A truncated-SVD reconstruction can contain negative entries. Ordinary rank $k$ also does not guarantee nonnegative rank $k$.
- Consequently, CA alone does not establish an identifiable nonnegative mixture or unique linked vertices.
- After arbitrary diagonal rescaling, the CA geometry belongs to the **rescaled table**. Its inertia generally differs from the Pearson statistic of the original count table.

The most useful payoff is currently missing. With Expression scaling and $T = 1$, Figure 2's nontrivial projected feature and sample coordinates correspond to the classical CA principal coordinates. GDS then fits linked vertices and component masses within this geometry. The manuscript should acknowledge earlier CA–latent-class and latent-budget relationships.

Relevant internal sources: `README.md`, Mathematical Notation; `artifact/20261208_dual_simplex_trifactorization_literature.md`, Topic 1; `artifact/handoff/20261217-1714_committee_ca_svd_narrative_review_response.md`, §1, manuscript commit `c473e8572d299842290c8e4240ed6abaa4749ec2`.

### 3.2. The Poisson bridge

Keep the geometric identity and the statistical motivation separate.

For independent Poisson counts with **fixed known** means $\mu_{ij} = N r_i c_j$, Pearson-standardized residuals have unit variance. This provides a direct interpretation of the inverse-square-root weights.

Three qualifications matter.

- In ordinary CA the margins are estimated from the observed table. Residuals become correlated, and their individual variances generally differ from one.
- For a mixture, the cell means generally differ from their independence expectations. Expression weighting need not balance Poisson variance across rows and columns.
- Landa targets row- and column-average variance balance. Even the population construction need not equalize every entry's variance. Fitting the weights to noisy observations adds dependence.

A defensible transition would be:

> The inverse-square-root weighting in correspondence analysis also has a statistical interpretation for Poisson counts under independence. In our mixture simulations, Expression scaling distributed Poisson noise nearly evenly across expression bins and produced recovery errors similar to Poisson bi-whitening (Fig. 3). This agreement need not extend to arbitrary mixtures.

Avoid presenting Figure 3 as establishing a general equivalence between CA and Poisson bi-whitening.

### 3.3. Can an education contingency table carry a main figure?

**Yes, if the example makes the geometric contribution tangible.** A textbook CA demonstration alone is insufficient for the intended journals.

I recommend four compact panels.

| Panel | Purpose |
|---|---|
| A | Display the observed education table, category frequencies and departures from independence. |
| B | Show corresponding CA row and column coordinates with inertia explained. |
| C | Overlay fitted linked simplices and translate their vertices and masses into interpretable category profiles or latent budgets. |
| D | Examine stability and sensitivity to scaling, including changes in rare-category influence and reconstructed probabilities. |

For success, establish the following:

- The table has adequate category diversity on both sides for the chosen rank.
- The rank is justified by structure and stability. Do not force triangles onto a nearly one-dimensional association.
- The fitted vertices and their interpretations are reproducible under resampling or reasonable perturbations.
- The reconstruction is assessed on the original table scale, with negative values or constraint violations disclosed.
- Alternative scalings are evaluated fairly. A changed configuration under Uniform does not by itself demonstrate distortion.

A particularly important missing connection is that **a contingency table does not require the same sum-to-one $H$ assumption as the deconvolution problem**. For the education example, use normalized component profiles, masses and conditional mixture weights. The Figure 2 barycentric matrices already provide the natural interpretation.

An education table could work well for *Nature Methods* if it reveals the methodological advance in a readily understood example. For *Nature Communications* and especially *Genome Biology*, the justification depends more heavily on whether this example helps interpret a consequential biological result.

I would move the education example to the supplement if it yields arbitrary or unstable vertices, or if the only clear result is that Expression reproduces CA.

## 4. The five-figure narrative

### Recommended sequence

| Figure | Scientific question |
|---|---|
| 1 | When does Uniform scaling become vulnerable to noise? |
| 2 | Can the weighting change while retaining linked dual simplices? |
| 3 | How does scaling affect recovery under different noise models? |
| 4 | How does this geometry relate to CA, and what do fitted vertices add? |
| 5 | Does the freedom to choose scaling improve biological inference? |

I prefer **CA/education fourth and TCGA fifth**. It keeps the count-weighting interpretation close to the Poisson result and ends with the strongest biological application.

Swapping the last two figures would preserve biological momentum through Figure 4, but risks ending the manuscript with a smaller illustrative result. If education cannot earn a main figure, I would shorten the CA explanation and move the example to the supplement before choosing that reversal.

### CA attribution should occur earlier

Respect the decision to keep CA out of Figure 2 artwork. Add one sentence to the Results immediately after introducing the marginal-weighted SVD:

> Under Expression scaling, the nontrivial components of this decomposition give the principal coordinates of correspondence analysis, as we examine below.

Include the appropriate classical CA citation there. Reserve the explanation and example for Figure 4.

This also clarifies the novelty. The established decomposition supplies the coordinates. The manuscript's contribution concerns the linked simplex construction, scaling freedom and their consequences for recovery.

## 5. What Figure 5 must establish

TCGA must answer the practical question left open by Figure 3. **How should a researcher choose a scaling when the true noise model and latent factors are both unknown?**

### 5.1. Resolve the input and estimand first

| Input | Required interpretation |
|---|---|
| Raw counts | Preserve count-scale information. Account for library-size variation explicitly before interpreting recovered coefficients as proportions. |
| CPM or depth-normalized counts | Appropriate for a compositional RNA-mixture interpretation under stated assumptions. The transformed observations no longer follow the original independent count model. |
| TPM | Adds gene-length and compositional normalization. State which biological quantity the fitted weights represent and why that scale is appropriate. |

Figure 2's component-scale least squares cannot generally remove arbitrary sample-specific sequencing depths. Component-wise scale ambiguity and sample-wise depth variation are different problems.

Moreover, estimated RNA fractions need not equal cell fractions when cell types have different RNA content. This distinction must survive into the interpretation of predicted tumor purity.

### 5.2. Minimum evidence for a persuasive TCGA figure

- **A biological endpoint with independent support.** For example, tumor purity assessed using matched DNA-based estimates or pathology. Expression-derived estimates such as ESTIMATE are complementary comparators, with shared-input limitations.
- **A matched scaling comparison.** Uniform and Expression GDS at minimum, with Homoskedastic and QVF desirable. Keep sample selection, rank, gene filtering and fitting conditions comparable.
- **A realistic external method comparison.** Include a relevant established deconvolution approach for the stated biological task.
- **Robustness to gene filtering.** Evaluate whether alternative scaling retains useful low-expression markers while reducing sensitivity to noisy features.
- **Component validation and stability.** Check marker enrichment, resampling stability, rank sensitivity and cohort or subtype dependence.
- **A defensible selection procedure.** Avoid selecting scaling and rank using the same external endpoint subsequently reported as validation.

Real bulk RNA-seq includes depth differences, overdispersion, biological heterogeneity and correlated gene expression. The Figure 3 NB and Mul simulations motivate this comparison. They do not determine which scaling should win on TCGA.

My preferred transition is:

> The contingency-table example showed how observed category totals determine the geometry of Expression scaling. Bulk RNA sequencing adds variation in sequencing depth and biological composition. We therefore tested how scaling affected the recovery of tumor-associated expression profiles and sample composition in TCGA.

## 6. Independent audit of the Lead’s feedback

| Lead point | Verdict | Qualification |
|---|---|---|
| Restore simulations as Figure 3 | **Agree** | Directly fulfills Figure 2's closing promise. |
| Mul recovery claim is backwards | **Agree** | Independently verified the matched $H$ reversal. $W$ is less decisive. |
| Normal spectral claim is incorrect | **Agree** | Relative separation remains substantial under Expression/Landa. |
| Linear axes hide the reversal | **Agree** | Prefer paired ratios or magnification, with separate handling of noiseless errors. |
| Normal noise is spread across hundreds of orthogonal dimensions | **Disagree** | Plausible, but the supplied variance shares and singular-value ratios do not establish this mechanism. |
| Nearly equal Poisson/Mul contributions across bins are important | **Agree, qualify** | Report approximate aggregate balance. Avoid claiming exact whitening from three bin averages. |
| Expression and normalized Landa coincide at positive rank one | **Agree** | The proposed explanation through background-feature dominance in these simulations remains untested. |
| Landa induces marginals through the leading singular pair | **Agree** | Distinguish variance-balancing multipliers from the resulting profile weights. |
| Homoskedastic/QVF should enter the narrative | **Agree** | Especially important for showing improvement over ordinary SVD subspaces. |
| QVF automatically recovers the best scaling | **Modify** | Competitive in several conditions. It does not attain the lowest reported median in every regime, including NB and Normal. |
| Raw ratio stays at or below 0.26 | **Disagree** | Mul at SNR 1 has median approximately 0.263, with individual values reaching approximately 0.329. |
| CA norm contains a missing minus sign | **Disagree** | The supplied page image shows both negative exponents. |
| CA needs unit-total and independence-component explanations | **Agree** | Also add fixed weights, possible negative reconstructions and the ordinary/nonnegative rank distinction. |
| Poisson weighting explains Figure 3 | **Modify** | It motivates an interpretation under restricted assumptions. It does not establish the mechanism in general mixtures. |
| Uniform should demonstrate distortion of rare education categories | **Modify** | Test sensitivity without presupposing that Uniform is wrong. |
| Brief early CA attribution | **Agree** | Add to Figure 2 prose while preserving the artwork decision. |
| CA fourth, TCGA fifth | **Agree conditionally** | Keep the education example only if it demonstrates a credible GDS contribution. |
| TCGA depth, NB and normalization concerns | **Agree** | Add the RNA-fraction versus cell-fraction distinction and independent endpoint validation. |
| Methods and provenance reconciliation | **Agree** | Necessary before treating the figures as one quantitatively matched experiment. |

The Raw ratio correction uses `figure/fig4/panelC/input_data.rds`, `ratios`, manuscript commit `c473e8572d299842290c8e4240ed6abaa4749ec2`.

**The most important additional point beyond the Lead’s review** is that Figure 3 already provides a counterexample to a simple spectral-separation explanation. Under Poisson, Raw has a smaller median spectral ratio while Expression GDS recovers $H$ more accurately. The manuscript should distinguish the quality of the observed spectrum, recovery of the reconstruction subspaces and recovery of the final factors throughout.

## 7. Evidence and limitations

**Visual materials actually opened**

- `figure/fig1/figure1.png` — master `figure/fig1/figure1.svg`
- `figure/fig2/figure2.png` — master `figure/fig2/figure2.svg`
- `figure/fig4/figure4.png` — proposed Figure 3 review target, master `figure/fig4/figure4.svg`
- `figure/fig2S/figure2S.png` — master `figure/fig2S/figure2S.svg`
- `out/fig3-4/page-1.png`
- `out/fig3-4/page-2.png`, reopened to check the equation

**Numerical and implementation provenance**

I inspected the saved Figure 4 A–D inputs and supplementary C–D inputs, including the matched recovery records, as well as the extraction and rendering definitions.

- Manuscript HEAD `c473e8572d299842290c8e4240ed6abaa4749ec2`. Figure 2 Results and artwork were reviewed in their working-tree state.
- Figure 4 and supplementary reader: GeneralDualSimplex 0.47.0, `337174d007a9205e0fc6368ead65c7e265eae340`.
- Main archived input SHA-256 `eea9198b1edd53ddbb947f3bd37aa5671a054843b1e96a4974c4b90ddc67f772`.
- Supplementary archive SHA-256 `8837d476cd8cc084dfb9ef57f18e721e42fbd4b551839c16ce142ebb3a856725`.
- Working-tree Figure 1 records GeneralDualSimplex 0.49.0, `69f2b577787720e0595f7cd17d2318c22e84a67e`, and a different archive checksum.

Sources: `figure/fig4/panel*/package_commit.txt`, `figure/fig2S/panel*/package_commit.txt`, `figure/fig1/README.md` and `figure/fig1/panelE/package_commit.txt`.

**Unavailable or unverified evidence**

The original uploaded PDF was reviewed through the supplied page images. The generating commits of the simulation archives are unknown. I did not regenerate the figures, establish numerical identity across archive generations, independently verify the primary literature citations, or inspect a selected education table or a proposed TCGA analysis. No evidence supplied establishes the proposed noise-concentration mechanism, unique education-table vertices or real-data superiority.

No files were edited, created or deleted. No experiments were run.

**Bottom line:** The proposed five-figure sequence is scientifically coherent. Its strongest version presents scaling as an empirically consequential choice, acknowledges the multiplicative reversal, credits CA early, and makes TCGA the test of whether this flexibility yields useful biological inference.
