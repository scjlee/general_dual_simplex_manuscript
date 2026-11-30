# Figure 2 mathematics check (2026-11-30)

Source draft: `figure2_outline_long.pdf` (user upload, 2026-11-30, page 2).
Notation: `README.md`. Package: GeneralDualSimplex 0.44.0, checkout
`18a2f2151b6d3601e033c3d10f96765259b34394` (clean `R/` and `src/`), installed
in a scratch library `/tmp/gdslib` for the checks only; the repository renv
still holds 0.38.0, which lacks the `Landa` and `homoskedastic` types.

Scripts (ignored scratch): `out/20261130_fig2_check/identities.R` (A, C, D)
and `out/20261130_fig2_check/exponent.R` (E).

## Corrections to the draft

| Panel | Draft | Figure | Reason |
|---|---|---|---|
| A | ΣW̃ = 1 ∀ i in 1…m | Σ_i W̃_ij = 1, j = 1, …, k | W̃ is m × k; its columns (index j) sum to 1 over the rows i. |
| A | ΣH̃ = 1 ∀ j in 1…m | Σ_j H̃_ij = 1, i = 1, …, k | H̃ is k × n; its rows sum to 1 over j = 1…n, not m. |
| A | ΣΣM = ΣΣV | Σ_j M_jj = Σ_ij V_ij | Same claim; M is diagonal. |
| C | leading singular triplet (√a, √b, 1) | σ₁ = 1, S₁,* = (√a)ᵀ, R₁,* = (√b)ᵀ | Same claim; the triplet order was ambiguous. |
| C | Define projection matrix | Projection matrices; first rows Φ₁,* = 1ᵀ, Ψ₁,* = 1ᵀ | Two matrices. The first rows explain why D drops coordinate 1. |
| C, D | subscript ӿ | * | The draft glyph was a dingbat; Liberation Sans lacks ∗ (U+2217). |
| E | Z_ij ≈ C^p V_ij | Z_ij ≈ κ C_ij^p V_ij | Holds only up to a constant κ (for example 1/s for homoskedastic). |
| E | C ≈ c₀ (Σ_p V_pj Σ_q V_iq)^−1 V_ij | C_ij = (Σ_j′ V_ij′)(Σ_i′ V_i′j) | With the draft's C no exponent works in general (see below). The index p also clashed with the exponent p. |

A labels the left matrix V, as in the draft. With README's definitions this is
the case r = c = 1 (W̃ = W D_w⁻¹, w = Wᵀ1). The same identities hold for
Ṽ = D_r V D_c with README's W̃, H̃ and M.

## A, C, D: derivations and numerical check

- A: Ṽ = D_r W H D_c = (D_r W D_w⁻¹)(D_w D_h)(D_h⁻¹ H D_c) = W̃ M H̃.
  1ᵀ W̃ = (Wᵀ r)ᵀ D_w⁻¹ = 1ᵀ; H̃ 1 = D_h⁻¹ H c = 1;
  Σ M_jj = Σ_j w_j h_j = rᵀ W H c = 1ᵀ Ṽ 1.
- C: Z √b = D_a^−1/2 Ṽ 1 = √a and Zᵀ √a = √b, with ‖√a‖ = ‖√b‖ = 1
  (Σa = Σb = 1). For non-negative Z this positive pair belongs to the largest
  singular value (Perron–Frobenius), so σ₁ = 1. It is unique when σ₂ < 1
  (connected support). Φ₁,* = (√a)ᵀ D_a^−1/2 = 1ᵀ and Ψ₁,* = 1ᵀ.
- D: X = H̃ Ψᵀ has first column H̃ 1 = 1; Ω = Φ W̃ has first row 1ᵀ W̃ = 1ᵀ.
  Ω M X = Φ W̃ M H̃ Ψᵀ = Φ Ṽ Ψᵀ = S_1..k,* Z R_1..k,*ᵀ = Σ_1..k,1..k.
  Features: V_ss Ψᵀ = B_ss X; samples: Φ V_fs = Ω B_fs. Each point therefore
  keeps its barycentric coordinates under the projection. The figure uses
  this to place the same points in the 3D and GSVD views.

`identities.R` (m = 30, n = 12, k = 3, seed 2, prescribed Dirichlet(4)
marginals) gave every residual ≤ 7.1e-15 and σ = 1, 0.359, 0.227, 9.5e-17.

## E: derivation

Write R_i = Σ_j V_ij, K_j = Σ_i V_ij, T = Σ_ij V_ij and C_ij = R_i K_j.
For any scaling, Z_ij = r_i c_j V_ij / √(a_i b_j).

- Expression (`r = 1/T`, `c = 1` in `ScaleDSO`): a_i = R_i/T, b_j = K_j/T,
  so Z_ij = V_ij / √(R_i K_j). Exact for every V: p = −1/2, κ = 1.
- Homoskedastic: the package documents Z = V/s (s = leading singular value
  of V). Exact for every V: p = 0, κ = 1/s.
- Uniform: if V has rank 1, V = R Kᵀ/T, the Sinkhorn weights satisfy
  r_i c_j = T / (m n R_i K_j), so Z_ij = T V_ij / (√(mn) C_ij): p = −1.
- Landa: Z = D_f V D_g / s with f ∝ √u, g = √v and u, v the uniform Sinkhorn
  weights. For rank-1 V, u_i v_j ∝ 1/C_ij, so Z_ij ∝ C_ij^−1/2 V_ij: p = −1/2.
- General rank-1 rule: prescribing a ∝ R^α and b ∝ K^α gives
  r_i c_j ∝ a_i b_j / C_ij and Z_ij ∝ C_ij^(α/2 − 1) V_ij. Uniform is α = 0,
  Expression and Landa α = 1, Homoskedastic α = 2.

With the draft's C' = c₀ V_ij / C_ij, the table cannot hold: for rank-1 V,
C' is constant and Uniform Z is constant, while V varies, so Z ≈ C'^p V fails
for every exponent p (reviewer's argument). The figure uses C_ij = R_i K_j.

Scope: rank one is sufficient, not necessary, for Uniform and Landa; constant
row and column sums also make both laws exact. Away from these cases the
derivation gives no error bound; the rank-3 run below is one measured example.

`exponent.R` (package 0.44.0, `18a2f21…`) regressed log(Z/V) on log C:

| V | Uniform | Expression | Landa | Homoskedastic |
|---|---|---|---|---|
| rank 1 (300 × 40): slope | −1.0000 | −0.5000 | −0.5000 | −0.0000 |
| rank 1: residual sd | 2.7e-15 | 3.6e-16 | 5.0e-16 | 2.5e-16 |
| rank 3 (300 × 40): slope | −0.9949 | −0.5000 | −0.4975 | −0.0000 |
| rank 3: residual sd | 0.054 | 4.6e-16 | 0.027 | 5.9e-15 |
| rank 3: fitted α in a ∝ R^α | −0.0000 | 1.0000 | 1.0050 | 2.0048 |

The rank-3 run is consistent with the derivation: Expression and Homoskedastic
are exact, while Uniform and Landa deviate.

Review: Codex, `artifact/handoff/20261130-0445_codex_figure2_math_review.md`.
Verdict: A, C, D indices and transposes correct; E exponents correct. It asked
for the scope wording above, the noiseless and unscaled qualifier for A and
the uniqueness condition in the caption, and fixed two label collisions in D. This is one random matrix; the size
of the deviation for real data is not measured here.

## Alternative C and E (`figure/fig2/alternative/`)

Claims added by the alternative panels:

- C: Z = SᵀΣR drawn as blocks. Column 1 of Sᵀ is √a, row 1 of R is (√b)ᵀ and
  σ₁ = 1 (as above). Components k+1..n have σ = 0 without noise, because Ṽ has
  rank k. Φ = S_1..k,* D_a^−1/2 (k × m) and Ψ = R_1..k,* D_b^−1/2 (k × n) have
  first rows 1ᵀ, a constant coordinate that D drops. S, Σ and R cell shades
  are schematic; Ṽ and Z use the `schematic.py` matrices.
- E: marginals a_i ≈ λR_i^α and b_j ≈ λ′K_j^α with α = 0, 1, 1, 2 for Uniform,
  Expression, Landa and Homoskedastic, and p = α/2 − 1 (rank-1 derivation
  above). Exact for every V: α for Uniform (uniform targets) and Expression
  (a = R/T, b = K/T); p for Expression and Homoskedastic. The others are
  exact when V has rank one; rank one is sufficient, not necessary.
- E sketch ("Schematic slopes"): log(Z/V) against log C for V_ij > 0,
  straight lines with slopes p. κ differs between scalings and only shifts a
  line, so offsets are arbitrary; the crossings are staggered because a common
  point would imply a false equality (Uniform and Expression cross at
  C = T²/(mn), Expression and Homoskedastic at C = s², reviewer). The sketch
  has no data. In the figure the row and column sums are ρ_i and γ_j, to
  avoid a clash with the matrix R of panel C.
- Exactness wording in the figure: "Exact for admissible V: α for Uniform and
  Expression; p for Expression and Homoskedastic. All entries hold when V has
  rank one." Admissible: connected support, and for Uniform the targets are
  reachable for the zero pattern. E is not an approximation claim for any
  class of higher-rank V.

Review: Codex, `artifact/handoff/20261130-0503_codex_figure2_alternative_review.md`.
Verdict: C correct; E exponents correct for the rank-one model. Requested and
applied: the footnote wording, staggered crossings with a "Schematic slopes"
label, defined constants, the ρ/γ rename, "omitted from plots in D", and
removal of the "+1" aside.

`exponent.R` now also fits β in b ∝ K^β. Rank 1: β = 0, 1, 1, 2 (to 4
decimals). Rank 3: β = 0.0000, 1.0000, 1.0248, 2.0422.

## Merge into the main figure (aesthetic revision, 2026-11-30)

The user approved the alternative and asked for layout changes. The main
`figure/fig2/make_fig2.py` now draws the alternative C, with √a, (√b)ᵀ and the
first rows 1ᵀ of Φ and Ψ shown as labelled strips and the "σ₁ = 1" label
removed (the Σ matrix shows it). E keeps only the weight exponent p. The α
row and the sketch are removed; their derivation above stays as background.
A's key properties keep the reviewed formulas without the index ranges. E's
note reuses the reviewed caption wording. No formula or claim was added, so
no review was run. `figure/fig2/alternative/` was removed.
