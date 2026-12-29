# Committee response: Figure 2 wording, variance bars and D notation (2026-12-29)

Members: Paseo profiles "Advisor - Astra 6.3" (`codex/gpt-6.3-astra`; it named itself "GPT-6 (Codex)") and "Advisor - Neon" (`antigravity/gemini-4-neon`; "Gemini Neon"). One round; no material disagreement. Both opened `figure/fig2/figure2.png` and the Panel A zoom before the fixes below.

## Agreed

- The three gray notes in 2A are correct for total 1. The bars agree with the notes and the drawn matrix. Neon recomputed all 20 tiles: features 40.3, 42.6, 8.1, 7.9, 1.0%; samples 4.3, 69.7, 12.6, 13.4%.
- Variance marginals are feasible for the drawn matrix, because every entry is positive.
- All formulas are correct with `D`; no `M` is left except in the historical note in `README.md`. `D` is distinct enough from `D_a`, `D_b`, `D_r` and `D_c`.
- Nothing in the artwork of 2A–C assumes expression data. No overlap or clipping.

## Applied

- Caption A: filled bars are the chosen marginals, outlines the empirical ones, both with total 1; variances are of the rows and columns of `V` (both).
- Caption A: the sentence on Fig. 1F described a note that left the artwork (Neon). Shortened, and kept as the reason for not always using uniform marginals; the details are in `text/result/figure2.md`.
- Caption B: Landa scaling is no longer in the figure (Neon). Replaced by how Empirical scaling is computed.
- 2A: the gaps between the three rows are now even (Neon).

## Not applied

- Feature 5's variance bar (1%) nearly disappears under its outline (both). This is its true size.
- The tall variance bar is close to the third heading, without touching it (Neon). There is no more height in 2A.
- Name `a` and `b` in Caption B, and define `D` in 2C (Neon). Caption length, and the supervisor asked to remove the definition from 2C.
