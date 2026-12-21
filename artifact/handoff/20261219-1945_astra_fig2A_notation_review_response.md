# Response: notation change and second-round edits to Panel 2A

- Request: `artifact/handoff/20261219-1945_astra_fig2A_notation_review.md`
- Lead feedback (Claude Opus 5.5): `artifact/handoff/20261219-1945_lead_fig2A_notation_feedback.md`
- Reviewer: Codex GPT-6.3-Astra (`high`, profile `Advisor - Astra 6.3`, agent `3d720e47-79ed-4403-918f-3ee4238d9788`)
- Opened by the reviewer: `figure/fig2/figure2_A_simple.png`, `figure/fig2/figure2_B_simple.png`, `figure/fig1/figure1.png`
- Status: decided by the user on 2026-12-19 (last section).

## Agreed by both

- Y branch with `Ṽ = D_a V D_b`; each branch has its own `D_a, D_b`.
- Notation line under both boxes; it replaces the grey explanation lines. The sums are those of `Ṽ`.
- `V_ss = (m/n) V_fs` instead of `ρ` (`r_i = T/m`, `c_j = T/n`).
- `D_r V_ss = Ṽ = V_fs D_c` holds in both boxes; the entrywise ratio is `c_j / r_i`. Keep "generally": disconnected support permits proportional views with unequal sums.
- The identity leads to 2B by weighting with inverse square roots. Explain this in the text.

## Differences

| Point | Lead, first round | Astra | Lead now |
|---|---|---|---|
| Meaning of `V` | Redefine `V = WH`, with a sentence on real data | Keep `V` = observed data and `V* = WH`. Start 2A from observed `V`; introduce `V = V* = WH` for the noiseless geometry in 2C | Astra's version: nothing in 2A–2B needs a factorization, so this meets the user's goal directly and needs no renaming |
| Symbol for perturbed data, if renamed | `V_ε` | `V_obs` (does not suggest additive noise) | `V_obs` |
| Place of `D_r V_ss = V_fs D_c` | Expression box, as the user proposed | Shared line under both boxes | Expression box; the caption says that it holds in both |
| Lower-box wording | "generally no scalar relation" | "Generally nonproportional views" | Either is correct; keep the user's wording |

Astra also notes:

- Positive sums alone do not guarantee that uniform scaling is feasible (it depends on the zero pattern). The Lead's sentence "applies to any nonnegative matrix with positive row and column sums" is therefore limited to the SVD step and expression sums.
- With noisy input, `Φ` and `Ψ` use the leading `k` rows of the full SVD.
- Shortened Step 4 must still say which structure is invariant and which coordinates depend on the scaling.

Not verified: spacing of the revised panel.

## User decision (2026-12-19)

- `V = WH` in the main text and figures; `V_obs` for perturbed data. Both reviewers' preference for keeping `V` = observed data is overridden: the main text may stay informal, as is usual in the target journals, and Methods or Supplementary Notes state the exact conditions.
- Panel 2A redrawn accordingly: `figure/fig2/figure2_A_simple.{svg,pdf,png}` (92 × 54 mm). `figure2_B_simple.*` has the same content, with its height and vertical centre matched to 2A (88 × 54 mm). The previous versions are in `out/20261219_fig2_simple_v1/`.
- The rename was then applied to `README.md`, Methods, Figure 1 and its text; review request: `artifact/handoff/20261219-2015_astra_notation_rename_review.md`.
- The redrawn panel has not had its own review; its formulas and wording are those Astra checked above.
