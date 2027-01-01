# Reviews of the Sinkhorn–Knopp steps in Figure 2B

Summaries by the Lead (Claude Opus 5.6). Both reviewers were fresh, read-only and are archived.

## 1. Draft artwork: Codex GPT-6.3-Astra (`c0a2a28d-1c7b-48a6-9cb4-9df1e993e66b`)

Opened the draft, the previous figure and the Panel B close-up; read `ScaleDSO.default` and `sinkhorn_prescribed` (GeneralDualSimplex 0.49.0, `69f2b577787720e0595f7cd17d2318c22e84a67e`). The steps are correct for feasible positive marginals of equal total and match the update order (rows, then columns).

| Point | Outcome |
|---|---|
| The panels can imply that every scaling is computed this way; Expression divides by the grand total, and Landa uses uniform balancing plus a leading singular triplet | Caption says that they compute their multipliers differently. The suggested heading "Sinkhorn–Knopp for prescribed marginals" was not used |
| "Repeat until both match" suggests that both targets are reached exactly | Now "repeat until convergence" |
| The superscript does not show that multipliers are cumulative | Explained in the caption |

## 2. Final figure, caption and text: Gemini 4 Neon (`0dbb2cb5-2226-4ade-aebb-7926dbed41c1`)

Opened the new and previous Figure 2 and Figure 1. Found all mathematical statements accurate, including that the drawn steps have the same limit for the Expression and Landa marginals.

| Point | Outcome |
|---|---|
| Caption A: "every noise model" is too broad | "every tested noise model" |
| Caption D: the key to the numbered circles was missing | Restored |
| Text: the sentence on Uniform and Expression as diagonal scalings should cite both panels | "(Fig. 2A,B)" |
| README: the arrow in Panel A held only the name, not the steps | Reworded |

Noted as missing: `text/method/method.md` has no equations for Landa scaling.
