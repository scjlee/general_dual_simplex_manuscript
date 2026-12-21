# Figure 2 Scope S1 — Lean 2-Panel Layout Blueprint (2026-12-18)

- **Status:** Rebuilt to committee-endorsed **Scope S1** (`Claude Opus 5.5` + `Codex GPT-6.3-Astra`, `artifact/handoff/20261218-2306_committee_fig2_scope_reduction_and_kleverov_box_response.md`) with user choices:
  1. **Flat 2D triangles** (no 3D cones, no tilted ambient-space sheets, no Panel A bottom convex-combination strip row).
  2. **No unit-total constraint** (arbitrary positive grand total `T = ∑_{ij} Ṽ_{ij} > 0`; neither `∑ Ṽ = 1` nor `T` / `1/√T` appears in the Figure 2 artwork; `README.md` notation sync tracked in `todo.md`).
- **Visual review render:** `figure/fig2/figure2_AB_draft.{svg,pdf,png}` (`180 × 99 mm`, 600 dpi PNG).
- **Backed-up prior Figure 2 files:** `figure/fig2/backup_20261218/` (commit `3a434f8`).
- **Single core message:**
  - *For any positive scaling, one marginal-weighted SVD identifies both simplex planes* (noiseless nonnegative rank-`k` mixture `V* = W H`; the unknown corners are linked by `Ω M X = Φ Ṽ Ψᵀ = Σ_k` and remain to be fitted).
- **Downstream panels demoted out of main Figure 2:**
  - Proposed Panel 2C (Uniform vs. Expression noiseless scatterplots) → Supplement (plot all scalings at a common total `T` when using shared axis limits; keep entry multiplier `a_i b_j / √(r_i c_j)` as one sentence in Results text).
  - Proposed Panel 2D (Generalized DualSimplex workflow) → Methods or opening panel of Figure 3.

---

## ASCII Wireframe (Scope S1 — 2 Panels, `180 × 99 mm`)

```text
+------------------------------------------------------------------------------+
| A  Any positive scaling preserves the two-simplex structure (noiseless k)    |
|                                                                              |
|  +----------------------+   +--------------------+   +---------------------+ |
|  | Uniform totals       |   | Any positive scale |   | Original totals     | |
|  | (Fig. 1; Sinkhorn)   |<--| W x H = V* -> V~   |-->| (Expression; V~=V*) | |
|  | [V_unif + flat bars] |   | V~ = D_a V* D_b    |   | [V* + computed bars]| |
|  | equal within rows &  |   |    = W~ M H~       |   | D_a = I, D_b = I    | |
|  | cols; V_ss=(m/n)V_fs |   | D_rV_ss = V~ =     |   | generally unequal   | |
|  | (proportional views) |   |   V_fs D_c         |   | r, c (generally not | |
|  | special case         |   | a,b>0; W~^T1=H~1=1 |   | proportional)       | |
|  +----------------------+   +--------------------+   +---------------------+ |
+------------------------------------------------------------------------------+
| B  For any positive scaling, one marginal-weighted SVD identifies both       |
|    simplex planes                                                            |
|                                                                              |
|  +--------------------+     +--------------------+     +-------------------+ |
|  | Feature simplex    |     | Generalized Dual   |     | Sample simplex    | |
|  | plane              |     | Simplex (rank-k)   |     | plane             | |
|  | V_ss Psi^T         |     |       SVD          |     | Phi V_fs          | |
|  | (X = H~ Psi^T)     |<----| Z=D_r^-1/2V~D_c^-1/2---->| (Omega = Phi W~)  | |
|  |                    | Psi |  = S_k^T Sigma_k R_k Phi |                   | |
|  |  [Enlarged flat 2D |     |--------------------|     | [Enlarged flat 2D | |
|  |   orange triangle  |     | Omega M X =        |     |  blue triangle    | |
|  |   Axis 2 / Axis 3  |o---o|   Phi V~ Psi^T =   |o---o|  Axis 2 / Axis 3  | |
|  |   open dashed X]   |  X  |   Sigma_k          |  Om |  open dashed Om]  | |
|  |                    |     | 1st coord constant;|     |                   | |
|  | * noiseless feats  |     | axes 2..k: planes; |     | * noiseless samps | |
|  | o corners (unkn.)  |     | corners linked     |     | o corners (unkn.) | |
|  +--------------------+     +--------------------+     +-------------------+ |
|  V_ss = D_r^-1 V~ = B_ss H~ (rows sum 1); V_fs = V~ D_c^-1 = W~ B_fs (cols 1)|
+------------------------------------------------------------------------------+
```

---

## Mathematical & Design Checklist (All Committee Fixes Applied)

1. **Zero `∑ Ṽ = 1`, `T`, or `1/√T` in the artwork:** Both central equations (`Z = D_r^{-1/2} Ṽ D_c^{-1/2} =(SVD)= S_kᵀ Σ_k R_k` and `Ω M X = Φ Ṽ Ψᵀ = Σ_k`) hold identically for any positive grand total `T = ∑_{ij} Ṽ_{ij} > 0`. In Methods/caption (with no dimension error): `Φ_{1i} = Ψ_{1j} = T^{-1/2}` for all `i, j`, `X_{*,1} = T^{-1/2} 1_k`, `Ω_{1,*} = T^{-1/2} 1_kᵀ`, `∑_t M_{tt} = T`, `M_{tt} = √T (X⁻¹)_{1,t}`, and Uniform `Z = (√(mn)/T) Ṽ`. When plotting multiple scalings on shared axis limits in the Supplement, normalize to a common `T` (e.g., `T = 1`) so coordinates share one scale.
2. **Exact Panel A icons & bars:** Right-hand bars are computed directly from the depicted `V*` matrix (`rowSums(V*)`, `colSums(V*)`); left-hand bars are computed from `V_unif`; center `Ṽ` icon uses a distinct non-uniform positive scaling (`V_gen`).
3. **Clean Panel B semantics:** Enlarged flat 2D triangles (`47.5 × 47.0 mm` each), axis labels `"Axis 2"` and `"Axis 3"` (not `ψ_2, φ_2`), legends `"noiseless features/samples"` and `"corners (unknown in practice)"`, directed `Ψ`/`Φ` projection arrows, undirected coupling connectors (`links X`, `links Ω`), and explicit `S_k = S_{1..k,*}`, `R_k = R_{1..k,*}`.
4. **Caption convex-combination sentence:** *"Each normalized feature is a weighted average of the k rows of H̃; each normalized sample is a weighted average of the k columns of W̃."*
