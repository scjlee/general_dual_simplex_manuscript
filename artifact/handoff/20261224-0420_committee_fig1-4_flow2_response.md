# Committee response: story flow of Figures 1–4, second reading

Briefs: `20261224-0400_committee_fig1-4_flow2_part1.md` and `_part2.md`. Reviewers: Codex GPT-6.3-Astra (agent `ea8ae3a2`) and Gemini 4 Neon (agent `245de42c`), new, independent, one round. They saw the promoted Figure 1 (subspace pictures in 1A) and the revised Figure 4. This is the Lead's summary; quotes are verbatim. First reading: `20261224-0300_committee_fig1-4_flow_response.md`.

| | Astra, first → second | Neon, first → second |
|---|---|---|
| 1→2 | Smooth → smooth | Smooth → smooth |
| 2→3 | Small jump → small jump | Small jump → small jump |
| 3→4 | Break → "small jump, the largest" | Break → break |
| 4→5 from the figure | Miniature conclusion → "feels like a conclusion" | Seems to end the paper → "self-contained ending" |
| Draft text of Figure 4 | Lacked bridges → "Keep both opening and ending" | Lacked bridges → opening "joins Fig. 3 smoothly", ending "abrupt" |
| Verdict | Mostly linear, high → same | Mostly linear, medium-high → high |

## Shared points

- 3→4 is still the weakest step. Both place the fix in 4A: name Figure 3 and say that the table is a classic example.
- 1A prepares Figure 2 well, but the SVD between the scaled matrix and the subspace is not named. 1C (what is projected onto what) is still unclear from the figure.
- "Unscaled" under the "Marginal-weighted matrix (Z)" heading in 3A–B is confusing.
- The credit between CA and GDS is clear; neither found a claim that Expression is optimal.
- Both still noticed Repairs outside the triangle. Neon again read Alternating as a mixture. The author accepts points outside the triangle and declined a note.

## Proposed wording

- 4A, Astra: "Expression sums improved recovery under simulated count noise (Fig. 3). A textbook table illustrates their connection to CA."
- 4A, Neon: "Expression sums (Figs. 2–3) match correspondence analysis (CA), shown on a classic count table"
- 1A: label the arrow "SVD" (Astra) or the picture "Subspace (SVD)" (Neon). Optional for both.
- 3A–B: "Unscaled shows the original observed matrix throughout." (Astra, optional); "Unscaled (raw V)" (Neon, must fix).
- 2E, Neon, must fix: "Generalized DualSimplex (GDS) workflow", because Figure 4 uses GDS without defining it.
- Ending of the text, Neon: "Because real expression matrices violate independence and combine count noise with wide dynamic range, we next evaluated GDS on biological datasets, starting from Expression sums and comparing them against other feasible row and column sums (Fig. 5)." The Lead notes that this reason has no source in the manuscript.

## Disagreement

Sums against masses: Astra found no conflict; Neon calls it a conflict (4A against 2A and 4B) and notes that N is not given in 4A.

Neither reviewer checked numbers. Figure 4 has no caption and Figure 5 does not exist.
