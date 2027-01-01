# Committee response: order of the correspondence analysis and real-data figures

Briefs: `20261224-0015_committee_story_order_part1.md` and `_part2.md`. Reviewers: Codex GPT-6.3-Astra (agent `c07b4ca1`) and Gemini 4 Neon (agent `06be7013`), independent, one round. Both report opening Figures 1–3 before the text, then the mock of CA panels A–D. This is the Lead's summary; quotes are verbatim.

Order X: real data (4), then CA (5). Order Y: CA (4), then real data (5).

| Question | Astra | Neon |
|---|---|---|
| Figures 1–3 | Links 1→2→3 given, no break reported | Links 1→2→3 given, no break reported |
| First open question after Figure 3 | Why are Expression and Landa so alike, when do they diverge, which to use? | Does it work on real data? (Expression vs Landa second) |
| Order X | CA "feels like an appendix" | CA after cancer data is "an anticlimax" |
| Order Y | Linear "with a narrower Figure 4" | Not linear; "stalls genomics momentum" |
| Decision | Y, medium confidence | CA to a Figure 2 subsection plus a supplementary figure, real data as Figure 4, high confidence; fallback X, never Y |
| Would change its mind | Real data favour another scaling, or follow Figure 3 directly: then supplement | A substantive non-omics dataset, or main-figure CA required (then X) |

## Both agree

- The CA figure carries too much if it also has to justify a default.
- Drop Panel E: it repeats Figure 3B, and mixing housetasks with simulated data breaks the figure.
- Figures 3 and 4 do not justify Expression as a general default for counts. The Poisson argument holds under independence only.
- Neither order explains when Expression and Landa diverge.
- Keep panels A–D (in the main text or the supplement). Compare scalings on the real data.

## Accepted wording for Expression

- Astra: "Expression scaling is a practical starting point for count data with predominantly Poisson-like variation. In our Poisson and negative-binomial simulations, it performed similarly to Poisson bi-whitening."
- Neon: "In rank-3 Poisson and NB simulations, Expression scaling matches Poisson bi-whitening without extra fitting, offering a simple baseline for counts to benchmark alongside Uniform and adaptive scalings on real data."

## Other proposals

- Astra, title: "Expression scaling recovers correspondence analysis maps and adds linked simplex vertices."
- Astra, opening of the real-data figure: "We chose Expression scaling as a starting point based on the count simulations and assessed sensitivity to the choice of sums."
- Astra, optional: Panel D "GDS fits linked vertices", because Repairs lies outside the triangle.
- Neon: the Figure 2 text and caption never mention CA although Panel 2D does (checked by the Lead: correct).
- Neon, optional: say in the Figure 3 text that Expression and Landa coincide when the sums already balance the table.

## Remaining dissent

Whether CA deserves a main figure. No second round was run: the reviewers differ on how much a visible CA figure is worth, which is the author's choice. Nobody had real-data results, a drawn Panel E or the wider simulations.
