# Committee response: figures-only reading of Figures 1–4 and check of Figure 4

Briefs: `20261224-0550_committee_fig1-4_flow3_part1.md` and `_part2.md` (Part 2 was sent only after the Part 1 answer). Reviewers: Codex GPT-6.3-Astra (agent `adc562da`) and Gemini 4 Neon (agent `43d5a5b6`), new, independent, one round. This is the Lead's summary; quotes are verbatim.

## Story, figures only

| | Astra | Neon |
|---|---|---|
| 1→2 | Smooth | Smooth |
| 2→3 | Smooth | Small jump (Landa is barely introduced) |
| 3→4 | Small jump | Break |
| Expects in Figure 5 | When Expression and Landa agree or diverge | Real expression data, and where scalings diverge |
| Verdict | Mostly linear, high confidence | Mostly linear, high confidence |

- Both noticed the 4A title, 4A line 1, the 4B subtitle and "(Fig. 4)" in 2D. The ratings of 3→4 are the same as in the second reading.
- Both call the new 4A line 2 worse than the old one: "same" has no clear referent, and "(Fig. 3)" is gone. Astra: "Expression sums (Fig. 3) give the row and column masses r,c used in correspondence analysis (CA)." Neon: "Expression sums (Fig. 3) use the same row and column masses (r, c) as correspondence analysis (CA)".
- Both leave Figure 3 asking why Expression and Landa agree. Neon: "Only text can fully motivate the domain shift and setting Landa aside". Astra: a label can communicate the change of purpose.
- Neon read 4B as explaining why Expression stabilizes count noise. The author does not claim this.

## Data and mathematics of Figure 4

Both recalculated all 52 cells and 17 masses from `figure/fig4/data/`, and verified `Z = √r √cᵀ + P/√N`, the CA masses, the match of CA and GDS principal coordinates (2e-15), the axis assignment (tasks ψ, arrangements φ), the inertia (48.69, 39.91, 11.40%) and `Ω M X = Σ` with the constant first coordinate restored (M = 0.42978, 0.26708, 0.30313). No data or mathematical error found.

- 4B note: independence alone does not give the Poisson SD. Astra: should fix; Neon: minor (`expected` is also an estimate).
- 4C note: say "principal coordinates" (Neon, minor).
- Caption: `Σ` has rank 3 and the first coordinate is 1 (Neon, minor).

Not checked: the counts against the original publication, a rerun of the fit, the SVG source.
