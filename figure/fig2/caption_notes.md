# Figure 2 caption notes (draft)

Figure 2 is a concept schematic. It shows no data, and no number in it
supports a claim. The mathematics is checked in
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
and φᵢ denote the i-th rows of Ψ and Φ. **e**, The three marginal choices tested and their
scaling properties. The power law Z_ij ≈ κC_ij^pV_ij relates Z to V, where C is
the product of the row and column sums of V. This power law is exact for
Expression; for Uniform and Landa it is exact when V has rank one and otherwise
a rank-one-based approximation without a general error bound. The Uniform marginal
reproduces the Sinkhorn scaling of Fig. 1. With the
Expression marginal, the SVD of Z is correspondence analysis of Ṽ with the
trivial dimension kept; with the Landa marginal, Z is Landa's bi-whitened
matrix up to a constant.

(About 265 words. At 180 × 167.1 mm the figure fits the guide's ~185 mm limit
for captions under 300 words. The footnotes and exactness note are in the
figure. Matrix values in a–c and point positions in d are illustrative.)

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
- e: the exponents follow the derivation in the math note. The relation is exact
  for Expression. For Uniform and Landa, rank one is sufficient but not
  necessary (constant row and column sums also suffice). Away from these cases
  the derivation gives no error bound; one random rank-3 matrix gave residual
  sd of log(Z/V) 0.054 (Uniform) and 0.027 (Landa).
- Cell colours: V and Ṽ are linear in log(value) between each matrix's own
  minimum and maximum on the Figure 1b blue–green–orange scale. Z uses the same
  log rule on a white-to-dark-grey scale (`Z_STOPS` in `make_fig2.py`), so it is not
  mistaken for Ṽ. Colours are not comparable across matrices.
