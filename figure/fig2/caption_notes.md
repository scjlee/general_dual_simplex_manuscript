# Figure 2 caption notes (draft)

Figure 2 is a concept schematic. Panels a–d and the e table show no data.
The e empirical trend (right) is computed from simulation archives; see
"Empirical trend" below. The mathematics is checked in
`artifact/20261130_figure2_math_check.md`.

## Draft caption

**Fig. 2 | Prescribed marginal scaling generalizes the DualSimplex method
while preserving the linked dual-simplex structure.**
**a**, Overview of the generalized DualSimplex method; the marginal choice
(a, b) is an input. **b**, Dual simplex factorization of the scaled matrix
Ṽ = D_rVD_c = W̃MH̃, with D_r and D_c found by Sinkhorn iterations for
prescribed targets (a, b) = (Ṽ1, Ṽᵀ1): the columns of W̃ and the rows of H̃
sum to 1, and the diagonal of M sums to 1.
**c**, Marginal standardization and singular value decomposition of Z: (√a)ᵀ
and (√b)ᵀ are leading singular vectors with σ₁ = 1 (unique when the support
of V is connected), so the projection matrices Φ and Ψ (rows 1..k) have first
rows 1ᵀ. Grey, components 2..k; light grey, components k+1..n, which are zero
without noise. **d**, Projection to the generalized singular vector (GSVD)
coordinates maps both simplices to (k − 1)-dimensional affine subspaces; ψᵢ
and φᵢ denote the i-th rows of Ψ and Φ. **e**, The three marginal choices tested and their scaling of V:
Z_ij/V_ij ≈ κ(ρ_iγ_j)^p, where ρ_i and γ_j are the row and column means of V
and κ is a positive constant. The relation is exact for Expression; for Uniform
and Landa it is exact when V has rank one. Up to a constant factor, Z
reproduces the Sinkhorn scaling of Fig. 1 (Uniform) and Landa's bi-whitening of
Poisson data (Landa); with the Expression marginal, the SVD of Z is
correspondence analysis of Ṽ with the trivial dimension kept. Right, empirical
trend in 20 noiseless simulations (k = 3; 2,153 features × 503 samples):
binned means of Z_ij/V_ij (dots), within-bin 5th and 95th percentiles
(bands) and least-squares fits on log scales (lines; fitted κ and p in the
inset); x axis log10(1/(ρ_iγ_j)).

(About 290 words. At 180 × 174.4 mm the figure fits the guide's ~185 mm limit
for captions under 300 words. The footnotes are in the figure; the exactness
statement is in the caption. Matrix values in a–c and point positions in d are illustrative.)

## Illustrative values

All from `figure/fig2/make_fig2.py` (Python standard library, no package
code); stored in `input_data.json`.

- a–c: W and H repeat the Figure 1b draws (`schematic.py`, seed 20261109;
  m = 6, k = 3, n = 5). V = WH is noiseless. The prescribed marginals a and b
  are drawn from Dirichlet(4), and Ṽ = D_rVD_c comes from Sinkhorn iterations
  (maximum relative row-marginal error 4.3e-14). W̃, M and H̃ follow README.md.
  The generator prints max |Ṽ − W̃MH̃| = 1.4e-17, max |a − W̃μ| = 2.8e-17 and
  max |b − H̃ᵀμ| = 5.6e-17. The marginal bars in b are proportional to a and b.
- d: the 300 feature dots, 200 sample dots and both triangles are read from
  Figure 1A (`figure/fig1/figure1.svg`, commit
  `1ffd7d8a51c304563aa0628eb04618340164cfbc`), so the 3D views match Figure 1A.
  The GSVD views place each dot at the same barycentric coordinates in its
  triangle; this matches V_ss Ψᵀ = B_ss X and Φ V_fs = Ω B_fs. All dots lie
  inside their triangles.
- e, table: the exponents follow the derivation in the math note. The relation is exact
  for Expression. For Uniform and Landa, rank one is sufficient but not
  necessary (constant row and column sums also suffice). Away from these cases
  the derivation gives no error bound; one random rank-3 matrix gave residual
  sd of log(Z/V) 0.054 (Uniform) and 0.027 (Landa). Expression targets are
  written a_i = ρ_i/Σρ because Liberation Sans has no ∝ sign.
- Cell colours: V and Ṽ are linear in log(value) between each matrix's own
  minimum and maximum on the Figure 1b blue–green–orange scale. Z uses the same
  log rule on a white-to-dark-grey scale (`Z_STOPS` in `make_fig2.py`), so it is not
  mistaken for Ṽ. Colours are not comparable across matrices.

## Empirical trend (e, right)

Data, not illustrative. Generator `figure/fig2/panelE/empirical_trend.R`,
extracted from the user's `261201_figure2.Rmd` (2026-12-01); it writes
`panelE/binned.csv`, `panelE/trend.csv` and `panelE/package_commit.txt`
(archive md5 sums, GeneralDualSimplex 0.44.0 loaded; archives packed by 0.42.0
for Uniform and Expression and 0.44.0 for Landa; generating commits unknown).

- Inputs: `/data/k3_simulation_balanced-population_with-pure_both-marginals_coord-optimization.rds`
  (Uniform, Expression) and `/data/k3_simulation_balanced-population_Landa_homoskedastic-marginals.rds`
  (Landa); NOISE = none, homoskedastic excluded: 20 seeds per marginal, each
  2,153 × 503 active entries. ρ_i, γ_j: row and column sums of the Uniform
  run's active V divided by n and m; the active V is identical across the
  three marginals (maximum relative difference 0). 360 entries with V = 0
  (Z/V undefined) are removed, leaving 21,659,060 per marginal.
- Dots: mean of Z_ij/V_ij in 200 equal bins of log10(1/(ρ_iγ_j)) (537 non-empty
  bin-marginal pairs), plotted at the bin median of 1/ρ_iγ_j; bands: 5% and
  95% quantiles.
- Lines and inset: ordinary least squares of log10(Z_ij/V_ij) on
  log10(1/(ρ_iγ_j)) over all entries; p = −slope, κ = 10^intercept.

| Marginal | p | κ | R² | residual sd (log10) |
|---|---|---|---|---|
| Uniform | −0.99924 | 0.024183 | 0.99951 | 0.019 |
| Expression | −0.500000 | 0.00096093 | 1.000000 | 2.4e-16 |
| Landa | −0.499998 | 0.00096092 | 0.999996 | 0.00090 |

Expression is exact by construction: κ = 1/√(mn) = 1/√(2153 · 503) =
0.00096093. Landa and Expression lines coincide in the plot; Expression is
drawn wide and solid, Landa dashed on top.
