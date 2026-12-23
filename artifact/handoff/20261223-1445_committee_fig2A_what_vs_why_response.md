# Committee response: does Panel 2A explain why?

- **Requests:** `20261223-1433_committee_fig2A_what_vs_why.md` (Round 1, blind, images only) and `20261223-1445_committee_fig2A_what_vs_why_round2.md` (Round 2, captions and mock-ups P and Q), both in `artifact/handoff/`.
- **Reviewers (both archived, outputs received in full):** Codex GPT-6.3-Astra (`22eab429-6999-43bd-ba91-02d073e32cdd`) and Gemini 4 Neon (`bfefad6d-2214-4442-90d6-7af8fe0bb46b`). Lead: Claude Opus 5.6.
- **Images:** `out/20261223_fig2A_committee/` (ignored scratch). Both reviewers state that they opened Figure 1, the user's 2A draft, P and Q. Panels 2B-E, Figure 3 and the manuscript text were withheld.

## Agreed

1. The image alone shows what is done, not why. Both inferred the reason only from Figure 1, with medium confidence.
2. Q (question title) gives the reason better than P (weight title), but neither is publishable. Q implies a noise test that Figure 2 does not contain. In P, "weight" is undefined.
3. Keep high/low expression labels and a line under each example. Keep the matching Expression bars and say why they match.
4. Do not call uniform sums harmful in general (multiplicative noise is the exception). Do not use `V_obs` alone.
5. Keep brown and blue. Row and column bars need a shared or stated scale.
6. Remaining risk: readers may take Expression as the recommended fix.

## Not agreed

| Topic | Astra | Neon |
|---|---|---|
| Is the caption enough for the original draft? | Yes | No |
| Title | "Uniform scaling can shift observed variance towards noise in low-expression features (Fig. 1F)" | "Target sums control feature and sample totals beyond uniform scaling" |
| Input label | `X`, with a note on B-D and E | Plain `V` |

## Lead synthesis (version R, not reviewed by the committee)

- Title "Row and column sums need not be uniform"; reason under Uniform, "Can shift variance to low-expression noise (Fig. 1F)".
- Plain `V`: `X` already denotes projected feature vertices.
- Row and column bars share one scale and one total.
- In the caption, replace "amplified their noise" with a statement about the share of observed variance.

Status: awaiting the user's choice. No figure, caption or manuscript file changed.
