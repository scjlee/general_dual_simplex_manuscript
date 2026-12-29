# Response: review of the six-panel Figure 4

Reviewer: GPT-6.3-Astra (`codex/gpt-6.3-astra`, medium), 2026-12-29. Verbatim.

**Verdict — Keep the six-panel design.** C makes the connection to Figure 2 clear. E gives F a distinct purpose. I found no errors in the displayed counts, residuals, scaling factors, inertia percentages or SVD formula under the caption’s stated rank condition. I recommend revising E’s title and F’s interpretation before promotion.

## 1. Findings requiring attention

| Severity | Location | Finding and proposed wording |
|---|---|---|
| **Misleading** | E title | “Overlaid CA maps leave pairs apart” implies that CA should bring particular pairs together. The separation depends on the choice of coordinates. Use **“Associated tasks and performers can lie apart”**. Keep the subtitle specifying principal coordinates. |
| **Misleading** | F caption | “Interior points are approximate mixtures of the corners, except Alternating and Official” confuses geometry in the displayed plane with representation of the full profiles. Both points are mixtures in the plane. Their projections omit most of their variation. Use **“Points inside each triangle are mixtures of its corners in the displayed plane. This plane represents Alternating and Official poorly because most of their squared distance from the average lies along the omitted axis.”** |
| **Misleading** | F title | “GDS finds the corners of the CA map” suggests that CA itself defines a unique set of corners. Use **“GDS fits paired corners to the CA maps”**. This also makes the addition to E clearer. |
| **Misleading** | Draft, paragraph introducing C | “The target marginals are those the table already has” is literally inaccurate for raw counts. Use **“The targets are the relative row and column marginals of the count table. Scaling the rows divides every count by the total, after which the columns already match their targets.”** |
| **Misleading** | Draft, final paragraph | “Whichever scaling is chosen for the CA map” risks conflating map coordinates with the choice of GDS marginals, and suggests independent fits under different scalings. Use **“The same fitted components pair the corners in all three CA displays (Supplementary Fig. X4).”** |
| **Error** | Draft, internal notes | “The sum to k equals Z only if k is the rank of Z” omits the independence term. Use **“The independence term plus the sum reconstructs Z at full rank. The sum alone reconstructs the standardized Pearson residuals.”** |
| **Error** | README, E and draft internal notes | The existing rendered report gives a maximum coordinate discrepancy of `2.109424e−15`. As an upper bound, `2e−15` is too small. Use **“less than 3 × 10⁻¹⁵ in the recorded calculation”** or **“to numerical precision”**. |
| **Error** | README, opening paragraph | `REVIEWLINE` remains in the text. Remove the placeholder when recording this review. The decision record also still contains `REVIEWEVIDENCE`. |

The first two findings matter most for scientific interpretation.

## 2. Numerical and mathematical checks

### A. Counts and masses — pass

I checked the displayed table against `data/counts.csv` and the existing report.

| Performer | Count | Displayed mass |
|---|---:|---:|
| Wife | 600 | 34% |
| Alternating | 254 | 15% |
| Husband | 381 | 22% |
| Jointly | 509 | 29% |
| Total | 1,744 | 100% |

The row totals, in figure order, are 176, 153, 108, 140, 122, 113, 120, 96, 139, 113, 139, 165 and 160. Their displayed percentages are all correctly rounded.

The use of **masses** in A–B is appropriate CA terminology. The transition to Empirical marginals in C is clear. Uppercase \(N\) resolves the previous conflict with Figure 2’s column count \(n\).

### B. Expected counts and residuals — pass

The formulas are correct:

\[
E_{ij}=Nr_ic_j,\qquad
P_{ij}=\frac{V_{ij}-E_{ij}}{\sqrt{E_{ij}}}.
\]

Dividing these Pearson residuals by \(\sqrt N\) gives the standardized residual matrix used in CA.

The displayed expected counts and residuals agree with the stored values at their displayed precision. For example, Repairs–Husband has 160 observed counts, an expectation of approximately 36.0464 and a Pearson residual of approximately 20.6456. The figure correctly displays 36 and 20.6.

**Optional — B caption.** Add “Expected counts are rounded for display.” This explains why recomputing a residual from the displayed integer expectation can give a slightly different answer.

The draft’s Poisson statement is correct under its stated model. It would be clearer to say **“Under an independent Poisson model, the square root of the expected count is its standard deviation.”** This avoids suggesting that fitted residuals necessarily have unit variance.

### C. One round of Sinkhorn–Knopp scaling — pass

For the raw count table, the target row marginal is the raw row total divided by \(N\). Thus the first row multiplier is

\[
\frac{r_i}{\sum_jV_{ij}}=\frac1N.
\]

After that step the column multiplier is

\[
\frac{c_j}{\sum_i V_{ij}/N}=1.
\]

The Laundry and Wife examples are correct. The resulting matrix is \(\widetilde V=V/N\).

The statement holds for the row-first order shown in Figure 2B, starting from the raw table with unit-total target marginals. Reversing the order would exchange the roles of the row and column factors. The general-total \(T/N\) statement in the README is also correct.

**Optional — C subtitle.** Make the order and scope explicit:

> The masses of CA are the Empirical marginals (Fig. 2A). Starting from the counts, one row step already gives both target marginals (Fig. 2B).

Keep the column arrow. It shows exactly why no further adjustment is needed.

### D. Decomposition and rank — pass with a presentation caveat

The displayed equation is correct at full rank:

\[
Z=S^T\Sigma R
=\sqrt{\mathbf r}\sqrt{\mathbf c}^{\,T}
+\sum_{i=2}^{k}\sigma_iS_{i\cdot}^{T}R_{i\cdot}.
\]

The stored report gives singular values approximately \(1,\ 0.7368,\ 0.6671,\ 0.3564\). The rank is four. The complete association term comprises components 2–4.

With three retained components, only the reconstruction of \(Z\) is approximate. The retained principal coordinates remain the CA coordinates, up to a common sign choice for each axis.

**Optional — D artwork.** The equality appears without its rank condition, while the label below says “Leading components”. A reader scanning only the artwork could apply the equality at \(k=3\). Add:

> Full rank here is 4. The maps retain components 2 and 3.

**Optional — D caption.** Replace the vague “holds both parts of B, in its own weighting” with:

> In the marginal-weighted matrix \(Z\), the first component represents independence. The remaining components reconstruct the standardized Pearson residuals at full rank.

Define \(\sigma_i\) as the singular values on the diagonal of \(\Sigma\). The caption already defines \(S\) and \(R\), and the artwork identifies their rows.

### E. Principal coordinates and percentages — pass

| Quantity | Checked value | Display |
|---|---:|---:|
| Holidays performed jointly | 153/160 = 95.625% | 96% |
| Repairs performed by Husband | 160/165 ≈ 96.97% | 97% in README |
| Laundry performed by Wife | 156/176 ≈ 88.64% | 89% in README |
| CA axis 1 inertia | 48.7% | 49% |
| CA axis 2 inertia | 39.9% | 40% |
| Retained inertia | 88.60491% | 89% in draft |
| Omitted inertia | 11.4% | 11% |

The README’s coordinate formulas, transposes and indexing agree with the repository notation and Figure 2. The distances of approximately 0.42 for Holidays–Jointly and 0.45 for Repairs–Husband agree with `coordinates.csv`.

The caption’s warning about cross-set distances is scientifically fair. I would retain the example and make the warning more specific:

> A task–performer distance in this display does not measure their association. Although 96% of Holidays counts are Jointly, their points lie apart.

Holidays and Jointly remain close relative to many other points. Their separation should illustrate how to read the display, without implying that CA incorrectly identifies their association.

### F. Corners, mixtures and the omitted axis

The stored report supports the hidden-axis claim. The omitted third CA axis accounts for:

- **11.4%** of total inertia.
- **89%** of Alternating’s squared distance from the average.
- **88%** of Official’s squared distance from the average.

These quantities have different denominators. The proposed caption wording in section 1 preserves that distinction.

The existing fit report also supports the stated negative shares for Repairs, Laundry, Holidays, Tidying, Wife and Husband. The fitted link has a maximum absolute discrepancy of approximately 0.0558.

**Optional — README, outside points.** Jointly also lies slightly outside. Its vertical coordinate is 1.026579, above the highest performer corner at 1.019118. The rounded share table obscures this. Add:

> Jointly also lies just outside its fitted corner.

The current caption gives examples of outside points, so its omission of Jointly is acceptable.

**Optional — draft, Tidying example.** Tidying is indeed near the midpoint between Laundry and Holidays, but it falls slightly outside the fitted triangle. A cleaner example would be:

> Dishes and Shopping lay near the middle of the edge joining the corners closest to Laundry and Holidays.

The report’s fitted shares support both examples.

The stored output supports the README’s seed, iteration count, loss, agreement of 49 of 50 starts, and exceptional loss near 1.90. It also supports the comparison with the previous positivity-solver corners using the earlier committed CSV.

I could not independently substantiate the stronger statement that **no** start reaches the stopping rule with the default update limit. The supplied Rmd checks the larger limit. Cite the existing shorter-run output if available, or narrow this to **“The displayed fit required 35,570 updates, above the default limit of 10,000.”**

## 3. Visual inspection and self-contained reading

I found **no misplaced panel references, clipped labels, obvious numerical transpositions or incorrect corner connections**.

The references to Figure 2A and 2B are correct. The row-first scaling order, marginal-weighted matrix, coordinate orientation and feature/sample color convention are consistent across the two figures.

I recommend the following smaller changes.

- **Optional — E.** The Alternating label is close to the Official point. Shift it slightly upward or left to reduce ambiguity.
- **Optional — F, task map.** The Laundry and Main meal observations partially cover corner 1. Holidays partially covers corner 3. Preserve the observed positions and consider a slightly larger open-circle outline.
- **Optional — F, connecting lines.** The thin dashed connections cross the performer axis and approach the Breakfast label. They are distinguishable from the triangle boundaries, but the shared dashed style invites confusion. A lighter solid connector or fine dotted connector would separate their roles.
- **Optional — caption.** Expand GDS at first use as “Generalized DualSimplex (GDS)”. CA is already expanded in A.
- **Optional — F caption.** Specify that there are three corners **in each map**. The current wording can initially sound like three corners total.

The maps in E and F use the same coordinates and scale. The artwork does not depict GDS moving observations together. To make the distinction unmistakable, I suggest:

> GDS leaves the points in E unchanged and fits three corners in each map. Matching numbers identify the two corners of each component. Thin dashed lines show these pairings only.

The figure’s dimensions agree with the README. The visible caption is already close to the stated 300-word threshold, so incorporate edits by replacement. The oversized equations and small subscripts remain known final-artwork exceptions.

## 4. Evidence and limits

**Visual materials actually opened**

- `figure/fig4/figure4.png` — active six-panel review target.
- `figure/fig2/figure2.png` — current Figure 2, including A–B.

I also inspected the Figure 4 SVG as source text. The editable master is `figure/fig4/figure4.svg`. I did not inspect the obsolete Figure 4 PDF or open the supplementary figure image.

**Numerical sources**

- `figure/fig4/data/counts.csv`, `coordinates.csv`, `corners.csv` and `package_commit.txt`, manuscript commit `18ccaf5550638321baaff3506dc6993ed25c28f0`.
- `figure/fig4/figure4_components.Rmd` and existing `figure4_components.html`, sections A–F, “The axis that is not shown”, “Points as mixtures of the corners”, “Compare with the stored figure data” and “Do other random starts give the same corners?”. The six-panel revision and rendered output are working-tree evidence. Reviewed manuscript HEAD `cdc11a1bc93d3519cd856c274d5dbd914aba57b3`.
- Previous `figure/fig4/data/corners.csv`, manuscript commit `9cf77e01012d9665d95c818c995282eb1bb816bf`.
- GeneralDualSimplex 0.49.0, package commit `69f2b577787720e0595f7cd17d2318c22e84a67e`.

**Unavailable or unverified evidence**

- Original survey publications, the original meaning of one count, Greenacre’s textbook terminology and the latent budget analysis citations.
- Independent solver execution, the complete default-limit start results and independent verification of the exploratory balanced-component explanation.
- Final-size print legibility and queried SVG text bounds.

I used existing results and manual arithmetic. I ran no experiments and made no file changes. The author’s `text/result/figure4.md` remains outside this review.
