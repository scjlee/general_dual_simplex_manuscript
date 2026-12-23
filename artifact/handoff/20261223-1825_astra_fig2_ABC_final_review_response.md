# Review response: promoted Figure 2

Reviewer: gpt-6.3-astra (high), fresh context. Brief: `artifact/handoff/20261223-1810_astra_fig2_ABC_final_review.md`. Lead's condensed record, not verbatim.

**Verdict: accept with changes.** The rescaled geometry of 2C, `M`, both reconstruction equations, the diagonal link, the titles, D's retained parameters and the Figure 1A colours all passed.

**Caption, must fix (applied by the Lead):** noise comparison (dominance, not a shift, separates multiplicative noise from the other models); first singular pair stated as proportional to `√r`, `√c` (positivity is not enough when the largest singular value repeats); feasibility defined by the zero pattern.

**Optional:** "Expression divides V by its grand total" and "arrows … represent" (both applied). Replacing the shared arrow label in 2A with "Positive diagonal scaling" (not applied: the user chose "Sinkhorn–Knopp").

**`text/result/figure2.md`, still open** (lines at `92088f21beeb37e65f2277b37a054732fcba510d`):

- L3: cite Fig. 1F for noise dominance; "Sinkhron" typo.
- L5: "keep the original property" overstates; say relative row and column sums.
- L10: uniform scaling needs feasible uniform sums.
- L20: "Fig. 2A, bottom" is now "middle".
- L21: "any" should be "any feasible positive" sums.
- L44, L53: do not imply that the leading pair is unique; specify the chosen pair.
- L46: the SVD of `Z` induces the marginal-weighted SVD `Ṽ = D_r Φᵀ Σ Ψ D_c`; they are not the same.
- L54: `V_ss Ψ` should be `V_ss Ψᵀ`; the second step projects onto the rows of `R`.
- L56: separate the constant normals (original axes) from the `√r`, `√c` normals drawn in 2C.
- L78: the displayed axis multipliers are `1/√r_i`, `1/√c_j`.
- L84: "leading k singular vectors of `Z`".
