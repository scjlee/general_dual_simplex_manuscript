# Committee response: Figure 2A–C mock-up (v1)

Brief: `artifact/handoff/20261223-1706_committee_fig2_ABC_mock.md`. Image: `out/20261223_fig2ABC_mock/ABC_v1.png`. One round. Reviewers: gpt-6.3-astra (high) and gemini-4-neon (xhigh), fresh context. Both had read README notation before the cold read, so it was not fully cold. Lead's condensed record, not verbatim.

| | Astra | Neon |
|---|---|---|
| 2A | ready | minor |
| 2B | minor | minor |
| 2C | major | major |

**Agreed**

- All formulas in A–C are correct for exact rank-k V with positive sums, compact SVD and the positive leading pair first.
- `Ṽ = D_r Φᵀ Σ Ψ D_c` is the marginal-weighted SVD; `SᵀΣR` is the ordinary SVD of Z.
- `ψ₁`, `φ₁` are normal to the planes for any positive sums. With unequal sums the other basis vectors generally leave the planes; a caption note alone is not enough.
- B's title needs "feasible".
- `Ω`, `X`, `M`, `T` block understanding of C. Keep `V_ss`, `V_fs` definitions in C.
- C should have a sentence title (Astra: optional; Neon: must fix).

**Different**

- Name of Z: Astra finds "marginal-weighted data" defensible, prefers "marginal-standardized"; Neon calls it misleading, prefers "Standardized Z" under the heading "Marginal-weighted SVD".
- C title: Astra "The two projected simplices share a diagonal link."; Neon "Projection bases link both simplices through Σ".
- Neon only: move "Sinkhorn–Knopp" off the Expression branch of A and name `Ṽ` there; feature line above sample line in C's box; W/H colours are swapped between Fig. 1A and Fig. 2C; small text looks ≤5 pt.
