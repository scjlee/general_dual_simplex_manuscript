# Committee response: story flow of Figures 1–4

Briefs: `20261224-0100_committee_fig1-4_flow_part1.md` and `_part2.md`. Reviewers: Codex GPT-6.3-Astra (agent `541f8352`) and Gemini 4 Neon (agent `70df806f`), independent, one round. Both report opening the figures in order before any text. This is the Lead's summary; quotes are verbatim.

| | Astra | Neon |
|---|---|---|
| 1→2 | Smooth | Smooth |
| 2→3 | Small jump (Landa was only a parenthesis in 2A; 2D's marker weighting disappears) | Small jump (same Landa point) |
| 3→4 | Break: "Household chores arrive without explanation" | Break: "Nothing in Fig. 3 points to CA, Pearson residuals, or chores" |
| 4→5 | "Feels like a miniature conclusion" | "Seems to end the paper" |
| Figure 4 | "A useful step once introduced" | "Currently a detour"; a light step if framed as Figure 5's baseline |
| Verdict | Mostly linear, high confidence | Mostly linear, medium-high confidence |

## Shared points

- 3→4 is the weakest step, and 4→5 lacks a lead into real data.
- The figure does not show how the Pearson residuals (4B) become the coordinates (4C).
- 4D should show that the fit or the map is approximate (Astra: Repairs outside the triangle; Neon: 11% of the inertia is off the plane, so Alternating invites a false mixture reading).
- 1A does not show the subspace step that 1C–D rely on. In Figure 3, readers ask why Expression and Landa match.
- CA is credited clearly, and the C and D titles work well together.

## Proposed changes

Astra, must fix:

1. 4A subtitle: "Expression sums use the weighting of correspondence analysis (CA)."
2. End of the Figure 4 text: "We next used Expression sums as a starting point on biological data and compared them with other choices of row and column sums."
3. 4D heading: "GDS fits linked corners to the map.", with "The triangles approximate the observed positions."

Astra, optional: text opening "Among the scalings that improved recovery under simulated count noise, Expression has a familiar statistical interpretation."; in 3A–B, label the grey comparator "Raw data (reference)".

Neon, must fix:

1. 4B: add "Expression sums: Z = √r√cᵀ + P/√N" under the Pearson residual formula.
2. Text bridges. Opening: "In simulations, Expression scaling—retaining relative row and column sums—restored deconvolution accuracy under additive and count noise (Fig. 3); this weighting defines classical correspondence analysis (CA) for contingency tables." Ending: "With Expression scaling anchored as a CA-equivalent baseline, we next applied GDS to real biological data, starting from Expression sums and comparing alternative scalings."
3. 4D: note "2D projection (89% inertia; 11% off-plane)" and flag Alternating and Official.
4. 4C–D: spell out CA and GDS, write "corners (vertices)", optionally draw the GDS dots in Figure 3's green.

Neon, optional: "Scale → SVD → fit simplices" in 1A; say in the Figure 3 text that balanced components cause the Expression–Landa overlap.

## Conflicts between figures

- Astra: open circles mean vertices in 2C–D and 4D, but CA points in 4C. "Unscaled" under the Z heading in 3A–B looks like another Z.
- Neon: orange means Uniform in Figures 1 and 3, but row sums and the feature simplex in Figures 2 and 4.

## Limits

Figure 4 has no caption and Figure 5 does not exist, so 4→5 is judged in advance. The reviewers did not check numbers.
