# Figure 2 caption notes (draft)

Figure 2 is a concept schematic. It shows no data, and no number in it
supports a claim. The mathematics is checked in
`artifact/20261130_figure2_math_check.md`.

## Draft caption

**Fig. 2 | Prescribed marginal scaling generalizes the DualSimplex method
while preserving the linked dual-simplex structure.**
**a**, Dual simplex factorization of a noiseless, unscaled non-negative matrix
V = W̃MH̃: the columns of W̃ and the rows of H̃ sum to 1, and the diagonal
matrix M carries the total of V. **b**, Overview of the generalized DualSimplex method.
**c**, Marginal standardization and singular value decomposition of Z: (√a)ᵀ
and (√b)ᵀ are leading singular vectors with σ₁ = 1 (unique when the support
of V is connected), so the projection matrices Φ and Ψ (rows 1..k) have first
rows 1ᵀ. Grey, components 2..k; light grey, components k+1..n, which are zero
without noise. **d**, Projection to the generalized singular vector (GSVD)
coordinates maps both simplices to (k − 1)-dimensional affine subspaces; ψᵢ
and φᵢ denote the i-th rows of Ψ and Φ. **e**, Each marginal choice re-weights
the entries of V in Z by a power p of C, the product of the row and column
sums of V.

(167 words. At 180 × 140.9 mm the figure fits the guide's ~185 mm limit for
captions under 300 words; under 150 words allows ~210 mm. The exactness note is in the figure. Matrix values in a and b and point positions in d are
illustrative.)

## Illustrative values

All from `figure/fig2/make_fig2.py` (Python standard library, no package
code); stored in `input_data.json`.

- a, b: W and H repeat the Figure 1b draws (`schematic.py`, seed 20261109;
  m = 6, k = 3, n = 5). V = WH is noiseless. a uses r = c = 1:
  W̃ = W D_w⁻¹, H̃ = D_h⁻¹ H, M = D_w D_h. The generator prints
  max |V − W̃MH̃| = 1.8e-15 and unit column sums of W̃ and row sums of H̃.
- d: the 300 feature dots, 200 sample dots and both triangles are read from
  Figure 1A (`figure/fig1/figure1.svg`, commit
  `1ffd7d8a51c304563aa0628eb04618340164cfbc`), so the 3D views match Figure 1A.
  The GSVD views place each dot at the same barycentric coordinates in its
  triangle; this matches V_ss Ψᵀ = B_ss X and Φ V_fs = Ω B_fs. All dots lie
  inside their triangles.
- e: the exponents follow the derivation in the math note. The relation is exact
  for Expression and Homoskedastic. For Uniform and Landa, rank one is
  sufficient but not necessary (constant row and column sums also suffice).
  Away from these cases the derivation gives no error bound; one random rank-3
  matrix gave residual sd of log(Z/V) 0.054 (Uniform) and 0.027 (Landa).
- Cell colours: V and Ṽ are linear in log(value) between each matrix's own
  minimum and maximum on the Figure 1b blue–green–orange scale. Z uses the same
  log rule on its own violet scale (`Z_STOPS` in `make_fig2.py`), so it is not
  mistaken for Ṽ. Colours are not comparable across matrices.
